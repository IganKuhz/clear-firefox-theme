# clear-firefox-theme

A transparent Firefox theme for Linux that follows Firefox's Nova colors in light and dark mode. It adds a translucent tint to the browser interface, but **does not blur the background**. Blur must be provided by your desktop, for example with [Blur My Shell](https://github.com/aunetx/blur-my-shell) on GNOME.

Based on [Transparent-Firefox-Linux](https://github.com/claria-tan/Transparent-Firefox-Linux) and adapted for Nova. Tested with Firefox 162.

## Screenshots

### Horizontal tabs

| Light | Dark |
| --- | --- |
| ![Firefox with horizontal tabs in light mode](images/tab-hor-light.png) | ![Firefox with horizontal tabs in dark mode](images/tab-hor-dark.png) |

### Vertical tabs and context menu

The context menu is styled to match Nova's main menu, with rounded items, matching spacing and an accent-colored highlight.

| Light | Dark |
| --- | --- |
| ![Firefox with vertical tabs and a context menu in light mode](images/tar-ver-light.png) | ![Firefox with vertical tabs and a context menu in dark mode](images/tar-ver-dark.png) |

### Toolbar customization

| Light | Dark |
| --- | --- |
| ![Toolbar customization in light mode](images/toolbar-custome-light.png) | ![Toolbar customization in dark mode](images/toolbar-custome-dark.png) |

### Following the system appearance

With Firefox's **Default** theme set to **Use Linux system theme**, the browser switches between light and dark appearance with the desktop. The theme keeps the browser frame translucent in both modes.

| Light | Dark |
| --- | --- |
| ![Firefox following the light system appearance](images/system-default.png) | ![Firefox following the dark system appearance](images/system-dark.png) |

### Interface details

The status panel floats above the window edge instead of being attached to the corner. The fullscreen warning turns Firefox's larger notice into a small pill-shaped popup, adapted from [u/ktm0407's design](https://www.reddit.com/r/FirefoxCSS/comments/1ufvm5u/) for a cleaner, less distracting look.

| Floating status panel | Fullscreen warning |
| --- | --- |
| ![Floating link status panel](images/status-float.png) | ![Pill-shaped fullscreen warning](images/fullscreen-pill.png) |

## Features

- Translucent Firefox interface with a 75% base tint.
- Light and dark colors from Firefox's active theme; GTK/GNOME colors are an optional alternative.
- Menus, panels and the focused address bar tinted at 95%.
- Nova-style context menus, a floating status panel and compact fullscreen and pointer-lock warnings.
- Transparent scrollbar tracks in the browser interface and internal pages.
- A translucent toolbar customization screen with a readable primary button.

The theme does not blur web pages or the desktop. Without desktop blur, the wallpaper remains sharp behind transparent parts of the window. Ordinary web pages keep their own backgrounds.

## Requirements

- **Linux only.** The CSS and installation scripts target Firefox on Linux; Windows and macOS are not supported or tested.
- Firefox with the Nova interface (introduced in Firefox 157). **Tested only with Firefox 162 on GNOME**; other versions or desktops may need adjustments.
- A desktop capable of displaying translucent windows.
- Optional: desktop blur, such as GNOME with Blur My Shell.

## Changelog

### v1.0.3

**Fixed**

- Only default labelled buttons now take the theme tint. Destructive buttons such as "Delete all" keep their red color, and ghost buttons such as VPN "Settings" keep their hover highlight.

### v1.0.2

**Fixed**

- Menus, labelled buttons and scrollbars are now limited to the main browser window. Library (and other Firefox windows) keep their original menus.

**Changed**

- Library: internal borders now share a single color and have square corners, including the Downloads list.
- Library: the search and "Name" fields use the unified border color, keeping Firefox's default focus ring.
- Library: selected rows, buttons and menu items use the main window's highlight color, with icons and text adapted for light and dark mode.

See [Releases](https://github.com/IganKuhz/clear-firefox-theme/releases) for the full changelog.

## Installation

First, enable `toolkit.legacyUserProfileCustomizations.stylesheets` in `about:config`.

### From a local copy

Download the repository, open a terminal in its folder and run:

```sh
bash scripts/install.sh
```

By default, the installer updates **all profiles** listed in `profiles.ini`. Use `-p NAME` to install in just one profile, or `-f DIRECTORY` to specify another Firefox profile directory, such as a Flatpak or Snap installation:

```sh
bash scripts/install.sh -f /path/to/firefox/profiles -p profile-name
```

Like Firefox GNOME Theme, the installer copies the theme into `chrome/clear-firefox-theme/` and adds an `@import` line to the profile's `userChrome.css` and `userContent.css`. It preserves existing CSS, makes a complete backup of any existing `chrome` folder, and prints its location. It does not enable the Firefox preference for you. Restart Firefox after installation.

If a previous version of this theme was installed directly in `chrome/`, the installer stops rather than loading both versions. Back up that folder and remove only the old theme's CSS before running the new installer.

### Manual installation

1. Open `about:profiles` and find your profile directory.
2. Back up any existing `chrome` folder.
3. Copy this repository's `chrome` folder into the profile directory.
4. Restart Firefox.

### One-command installation from GitHub

The repository is published on GitHub, so you can also install directly:

```sh
bash <(curl -fsSL https://raw.githubusercontent.com/IganKuhz/clear-firefox-theme/main/scripts/install-by-curl.sh)
```

Review downloaded scripts before running them.

### Uninstalling

Close Firefox and open your profile directory (find it through `about:profiles`). Remove the `@import "clear-firefox-theme/userChrome.css";` and `@import "clear-firefox-theme/userContent.css";` lines from the corresponding CSS files in `chrome/`, then remove **only** `chrome/clear-firefox-theme/`. Keep your other `chrome` files.

If you prefer to restore a previous setup, the installer printed a backup directory containing your old `chrome` folder. Preserve the current folder elsewhere before copying the backed-up one into your profile; check for any files added since installation.

Restart Firefox. The installer does not change your Firefox preferences, so there is no preference to undo.

## Customization

The theme works with its default settings. To change its colors or opacity, edit `chrome/userChrome.css` as described below.

### Color source

`chrome/userChrome.css` imports `chrome/theme/nova.css` by default. This uses the active Firefox theme's colors. To use GTK/GNOME system colors instead, replace that import with:

```css
@import "./theme/system.css";
```

Keep only one of the two imports and restart Firefox. Custom Firefox themes may produce different results from the Default theme shown in the screenshots.

### Opacity

Edit these values in `chrome/userChrome.css`:

- `--theme-primary`: base tint, currently **75%**.
- `--menu-opacity`: menus, panels, focused address bar and floating status panel, currently **95%**.
- `--pill-opacity`: fullscreen and pointer-lock warnings, currently **95%**.

The focused address bar sits over the already tinted toolbar, so its combined appearance can look more opaque than its own percentage suggests.

## License

This project's original contributions are offered under the [GNU General Public License v3 or later](LICENSE) (`GPL-3.0-or-later`).

The upstream CSS credited below was published without an explicit license. This repository's GPL notice does **not** grant rights to that third-party material; its reuse and redistribution still require authorization from the respective authors.

## Credits

- [Transparent-Firefox-Linux](https://github.com/claria-tan/Transparent-Firefox-Linux) by claria-tan: original transparency and interface CSS on which this project is based.
- [Minimal pill-style fullscreen warning](https://www.reddit.com/r/FirefoxCSS/comments/1ufvm5u/minimal_pillstyle_fullscreen_warning/) by u/ktm0407: basis for `chrome/fullscreen-pill.css`.
- [Zen Floating Statusbar](https://github.com/AmirhBeigi/zen-floating-statusbar/) by AmirhBeigi: inspiration for the floating status-panel treatment. The Firefox CSS here uses Firefox's own elements and theme variables.
