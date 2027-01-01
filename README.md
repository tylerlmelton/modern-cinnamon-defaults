# modern-cinnamon-defaults

Curated default Cinnamon desktop configuration providing a modern bottom-panel layout, enabled applets and extensions, and preconfigured spice settings — packaged for both **GitHub** (source install / CI) and **Launchpad PPA** (`.deb` packaging).

## What's Included

### Theme Defaults
- Consistent all-dark desktop (`Mint-Y-Dark-Teal` for Cinnamon, GTK, and window borders; `Mint-Y-Sand` icons; `Bibata-Modern-Classic` cursor)
- `color-scheme='prefer-dark'` on both `org.gnome.desktop.interface` and `org.x.apps.portal` so Fluent popups stay dark and symbolic tray icons render in white

### Panel Layout
- Single bottom panel (`1:0:bottom`), height `44px`, autohide disabled
- Zone icon sizing: right-zone `24px`, symbolic icons `28px` (left/center) and `16px` (right)

### Enabled Applets
| Zone | Position | Applet UUID | Instance ID | Config Included |
|------|----------|-------------|-------------|-----------------|
| Left | 0 | `fluent-weather@tylerlmelton` | `54` | Yes (`54.json`) |
| Center | 0 | `eleven-menu@tylerlmelton` | `43` | Yes (`eleven-menu@tylerlmelton.json`) |
| Center | 1 | `fluent-window-list@tylerlmelton` | `28` | Yes (`28.json`) |
| Right | 0 | `removable-drives@cinnamon.org` | `53` | Built-in defaults |
| Right | 1 | `cinnamon-clipboard-history@tylerlmelton` | `52` | Yes (`cinnamon-clipboard-history@tylerlmelton.json`) |
| Right | 2 | `CinnaTileApplet@tylerlmelton` | `41` | Built-in defaults |
| Right | 3 | `notifications@cinnamon.org` | `5` | Yes (`notifications@cinnamon.org.json`) |
| Right | 4 | `fluent-tray-and-controls@tylerlmelton` | `34` | Yes (`fluent-tray-and-controls@tylerlmelton.json`) |
| Right | 5 | `fluent-calendar-and-notifications@tylerlmelton` | `51` | Yes (`51.json`) |
| Right | 6 | `cornerbar@cinnamon.org` | `14` | Yes (`14.json`) |

### Enabled Extensions
- `RoundedCorners@klangman`
- `TilingCinnamon@tylerlmelton`
- `CinnaTile@tylerlmelton`
- `shake-cursor@tylerlmelton`
- `CinnaFrost@tylerlmelton`

## Installation

### From Source (GitHub)
```bash
git clone https://github.com/tylerlmelton/modern-cinnamon-defaults.git
cd modern-cinnamon-defaults
make check
sudo make install
```

### Applying to an Existing User
Installing the package automatically sets defaults for **new users** via:
- `/usr/share/glib-2.0/schemas/zz-modern-cinnamon-defaults.gschema.override`
- `/etc/skel/.config/cinnamon/spices/`

To apply the layout and spice settings to an **existing user** (with an automatic backup saved under `~/.config/modern-cinnamon-defaults/backups/`):
```bash
modern-cinnamon-defaults-apply
```

Useful options:
- `modern-cinnamon-defaults-apply --dry-run` — preview changes without modifying anything
- `modern-cinnamon-defaults-apply --spices-only` — copy spice JSON configs only
- `modern-cinnamon-defaults-apply --layout-only` — apply `dconf` panel layout and enabled spices only
- `modern-cinnamon-defaults-apply --once` — skip if already applied for this user (uses `~/.config/modern-cinnamon-defaults/.applied`)
- `modern-cinnamon-defaults-apply --force` — re-apply even if the `--once` stamp file already exists
- `modern-cinnamon-defaults-apply --restart` — restart Cinnamon after applying

## Building & Uploading to Launchpad PPA

### Build a Local `.deb`
```bash
sudo apt install debhelper devscripts dpkg-dev
dpkg-buildpackage -us -uc
```

### Build and Upload a Source Package to Launchpad
1. Update the target Ubuntu series in `debian/changelog` if needed (currently `resolute` for Ubuntu 26.04 / Linux Mint 27).
2. Build a signed source package:
   ```bash
   debuild -S -sa
   ```
3. Upload to your PPA:
   ```bash
   dput ppa:<your-launchpad-id>/<your-ppa-name> ../modern-cinnamon-defaults_1.0.2_source.changes
   ```

## Refreshing Captured Settings
To re-capture your live Cinnamon panel layout and enabled spice settings into this repository:
```bash
./scripts/capture-current-defaults.sh
git diff
```
Always inspect `git diff` before committing to ensure no personal paths, API keys, or location coordinates are included.

## License
GNU General Public License v3.0 or later — see [LICENSE](LICENSE).
