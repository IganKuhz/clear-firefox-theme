#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: scripts/install.sh [-f profiles_directory] [-p profile_name_or_path]
  -f  Directory containing profiles.ini (auto-detected by default).
  -p  Install in only this profile (default: all profiles in profiles.ini).
EOF
}

root=""
selected=""
while getopts ":f:p:h" option; do
  case "$option" in
    f) root=$OPTARG ;;
    p) selected=$OPTARG ;;
    h) usage; exit 0 ;;
    *) usage >&2; exit 2 ;;
  esac
done
shift $((OPTIND - 1))
if (($#)); then usage >&2; exit 2; fi
if [[ "$(uname -s)" != Linux ]]; then
  echo "This theme installer supports Linux only." >&2
  exit 1
fi

source_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
theme="$source_dir/chrome"
if [[ ! -f "$theme/userChrome.css" || ! -f "$theme/userContent.css" ]]; then
  echo "Cannot find the theme's CSS files in $theme" >&2
  exit 1
fi
if [[ -z "$root" ]]; then
  for candidate in "${XDG_CONFIG_HOME:-$HOME/.config}/mozilla/firefox" \
    "$HOME/.mozilla/firefox" \
    "$HOME/.var/app/org.mozilla.firefox/config/mozilla/firefox" \
    "$HOME/.var/app/org.mozilla.firefox/.mozilla/firefox" \
    "$HOME/snap/firefox/common/.mozilla/firefox"; do
    if [[ -f "$candidate/profiles.ini" ]]; then root=$candidate; break; fi
  done
fi
if [[ ! -f "$root/profiles.ini" ]]; then
  echo "Cannot find profiles.ini; specify its directory with -f." >&2
  exit 1
fi
root=$(cd -- "$root" && pwd -P)

# Firefox supports relative and absolute paths in profiles.ini.
mapfile -t entries < <(python3 - "$root/profiles.ini" "$root" <<'PY'
import configparser
import os
import sys
config = configparser.ConfigParser(interpolation=None)
config.read(sys.argv[1])
for section in config.sections():
    if not section.startswith("Profile"):
        continue
    path = config.get(section, "Path", fallback="")
    if not path:
        continue
    if config.get(section, "IsRelative", fallback="1") == "1":
        path = os.path.join(sys.argv[2], path)
    print(f"{config.get(section, 'Name', fallback=section)}\t{os.path.abspath(os.path.expanduser(path))}")
PY
)

profiles=()
for entry in "${entries[@]}"; do
  name=${entry%%$'\t'*}
  path=${entry#*$'\t'}
  if [[ -z "$selected" || "$selected" == "$name" || "$selected" == "${path##*/}" || "$selected" == "$path" ]]; then
    profiles+=("$path")
  fi
done
if ((${#profiles[@]} == 0)); then
  echo "No matching Firefox profiles found. Use -p to select a profile." >&2
  exit 1
fi

# Validate all targets before changing any profile.
for profile in "${profiles[@]}"; do
  if [[ ! -d "$profile" || -L "$profile/chrome" ||
        -L "$profile/chrome/clear-firefox-theme" ||
        -L "$profile/chrome/userChrome.css" ||
        -L "$profile/chrome/userContent.css" ]]; then
    echo "Invalid profile or symbolic link in $profile; no profiles were changed." >&2
    exit 1
  fi
  # Previous versions installed the CSS directly in chrome/. Stop rather
  # than load both the old and the new theme or overwrite user changes.
  if [[ -f "$profile/chrome/userChrome.css" ]] &&
     grep -qF '@import "./fullscreen-pill.css";' "$profile/chrome/userChrome.css" &&
     { grep -qF '@import "./theme/nova.css";' "$profile/chrome/userChrome.css" ||
       grep -qF '@import "./theme/system.css";' "$profile/chrome/userChrome.css"; }; then
    echo "Existing direct installation in $profile/chrome. No profiles were changed." >&2
    echo "Back up that chrome folder and remove only this theme's old CSS before retrying." >&2
    exit 1
  fi
  if [[ -L "$profile/chrome/clear-firefox-theme/theme" ||
        -L "$profile/chrome/clear-firefox-theme/userChrome.css" ||
        -L "$profile/chrome/clear-firefox-theme/userContent.css" ||
        -L "$profile/chrome/clear-firefox-theme/fullscreen-pill.css" ]]; then
    echo "Symbolic link in $profile/chrome/clear-firefox-theme; no profiles were changed." >&2
    exit 1
  fi
done

for profile in "${profiles[@]}"; do
  echo "Installing in $profile"
  if [[ -d "$profile/chrome" ]]; then
    backup="$profile/.transparent-firefox-backups/$(date +%Y%m%d-%H%M%S)-$$"
    mkdir -p -- "$backup"
    cp -a -- "$profile/chrome" "$backup/chrome"
    echo "Backup directory (contains the previous chrome folder): $backup"
  fi
  mkdir -p -- "$profile/chrome/clear-firefox-theme"
  cp -a -- "$theme/." "$profile/chrome/clear-firefox-theme/"
  python3 - "$profile/chrome" <<'PY'
from pathlib import Path
import sys
chrome = Path(sys.argv[1])
for name in ("userChrome.css", "userContent.css"):
    file = chrome / name
    line = f'@import "clear-firefox-theme/{name}";'
    content = file.read_text() if file.exists() else ""
    if line not in content.splitlines():
        file.write_text(line + "\n" + content)
PY
  if ! grep -Eq '^user_pref\("toolkit\.legacyUserProfileCustomizations\.stylesheets", true\);' \
    "$profile/prefs.js" "$profile/user.js" 2>/dev/null; then
    echo "Enable toolkit.legacyUserProfileCustomizations.stylesheets in about:config."
  fi
done
echo "Installation complete. Restart Firefox."
