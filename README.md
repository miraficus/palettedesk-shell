# PaletteDesk Shell

A Hyprland + Quickshell rice. A Hyprland (Lua config) desktop with a custom Quickshell shell: bar, launcher, control center,
notifications, lock screen, settings panel with themes and keybind editor, 32-band equalizer,
live lyrics, an audio mixer, a system monitor, night light, per-monitor wallpapers and display settings, wallpaper picker with search, album-cover wallpapers with a visualizer, and screen
recording. Colors follow the wallpaper through matugen (kitty, GTK, Qt, fish, Hyprland, Firefox).

![Desktop](docs/screenshots/desktop.jpg)

| Launcher | Control center |
| --- | --- |
| ![Launcher](docs/screenshots/launcher.jpg) | ![Control center](docs/screenshots/control-center.jpg) |
| **Settings: Themes** | **Wallpaper picker** |
| ![Settings](docs/screenshots/settings.jpg) | ![Wallpaper picker](docs/screenshots/wallpaper-picker.jpg) |
| **Dashboard** (calendar, weather, timers) | **Keybind cheatsheet** (`Super + /`) |
| ![Dashboard](docs/screenshots/dashboard.jpg) | ![Cheatsheet](docs/screenshots/cheatsheet.jpg) |
| **32-band equalizer** | **Desktop widgets** |
| ![Equalizer](docs/screenshots/equalizer.jpg) | ![Desktop widgets](docs/screenshots/desktop-widgets.jpg) |

## Highlights

- **29 built-in themes** plus a random-theme roller (pin a style and a color), your own saved themes, and shareable `.pdtheme` packs.
- **Drag-and-drop bar layout editor**, custom bar modules (any shell command as a chip), bar at the top or bottom, floating / attached / islands styles.
- **Color pickers** for every hex color setting (seed color, tint, accent override, custom borders and glow), and a fixed-seed mode that ignores the wallpaper.
- **Desktop widgets** (clock, calendar, now playing, CPU & RAM, weather, notes, lyrics, command output) with an on-screen edit mode.
- **Automation rules**: change theme, power profile or Do Not Disturb while on battery, in a fullscreen app, at a time of day or with an extra monitor, then restore.
- **Hot corners**, a keybind cheatsheet, a window switcher and workspace overview, a dashboard with timers, and a fully rebindable keymap.
- **Live lyrics**, album-cover wallpapers with a visualizer, a 32-band equalizer, an audio mixer, and screen recording.
- A global switch to stop themes from changing the screen shader (Themes → Theme options).

| **Color pickers** | **Bar layout editor** |
| --- | --- |
| ![Color picker](docs/screenshots/color-picker.jpg) | ![Bar layout editor](docs/screenshots/bar-layout-editor.jpg) |
| **Automation rules** | |
| ![Automation](docs/screenshots/automation.jpg) | |

## Themes

29 built-in themes (Settings → Themes), each a full look: wallpaper, colors, bar style, gaps, blur and animations. You can save your own too,
or roll a random one (`qs ipc call themes random [style] [color]`). The screenshots show the first nine and the newest nine.

| **Frosted Glass** | **Mocha Islands** | **Gruvbox Workshop** |
| --- | --- | --- |
| ![Frosted Glass](docs/screenshots/themes/frosted-glass.jpg) | ![Mocha Islands](docs/screenshots/themes/mocha-islands.jpg) | ![Gruvbox Workshop](docs/screenshots/themes/gruvbox-workshop.jpg) |
| **Nordic Taskbar** | **Everforest Zen** | **Rosé Pine Soft** |
| ![Nordic Taskbar](docs/screenshots/themes/nordic-taskbar.jpg) | ![Everforest Zen](docs/screenshots/themes/everforest-zen.jpg) | ![Rosé Pine Soft](docs/screenshots/themes/rose-pine-soft.jpg) |
| **Pixel Den** | **Mono Focus** | **Neon Transit** |
| ![Pixel Den](docs/screenshots/themes/pixel-den.jpg) | ![Mono Focus](docs/screenshots/themes/mono-focus.jpg) | ![Neon Transit](docs/screenshots/themes/neon-transit.jpg) |
| **Shinigami** (Death Note) | **Backrooms** | **Poolrooms** |
| ![Shinigami](docs/screenshots/themes/shinigami.jpg) | ![Backrooms](docs/screenshots/themes/backrooms.jpg) | ![Poolrooms](docs/screenshots/themes/poolrooms.jpg) |
| **Dreamcore** | **Midnight Seance** | **Tokyo Night** |
| ![Dreamcore](docs/screenshots/themes/dreamcore.jpg) | ![Midnight Seance](docs/screenshots/themes/midnight-seance.jpg) | ![Tokyo Night](docs/screenshots/themes/tokyo-night.jpg) |
| **Dracula** | **Solarized Dark** | **Kanagawa** |
| ![Dracula](docs/screenshots/themes/dracula.jpg) | ![Solarized Dark](docs/screenshots/themes/solarized-dark.jpg) | ![Kanagawa](docs/screenshots/themes/kanagawa.jpg) |

Also built in: Neon Cyberpunk, Glass Aurora, Paper Light, Terminal Mono, Sakura Zen, Synthwave Sunset, Brutalist, Deep Ocean, Retro CRT, Minimal Dock and Silksong.

## Requirements

- Fedora 44 with DNF, Arch Linux or an Arch-based distro
- **Hyprland 0.57 or newer** (this config is `hyprland.lua`, not the old `.conf`)
- **Quickshell 0.3.2 or newer** and **Matugen 4.0 or newer** on Fedora
- A Wayland session you can log in to; NetworkManager and bluetoothd running for the Wi-Fi/Bluetooth tiles

## Install on Fedora 44

```sh
git clone --branch fedora https://github.com/miraficus/palettedesk-shell.git
cd palettedesk-shell
./install.sh --dry-run
./install.sh
```

The installer asks before enabling the [Hyprland COPR](https://copr.fedorainfracloud.org/coprs/lionheartp/Hyprland/)
and the [Dux COPR](https://copr.fedorainfracloud.org/coprs/duxlabs/dux-repo/). It installs the DNF5 COPR plugin if needed,
updates the installed Qt 6 packages,
installs [the Fedora RPMs](packages/fedora.txt), checks that Quickshell starts, and installs JetBrainsMono Nerd Font for
the current user. The COPRs supply Hyprland and its utilities, including `hyprland-guiutils`, plus the newer Quickshell
and Matugen builds that Fedora's standard repositories lack. With dependencies and the font already installed,
use `./install.sh --no-packages` to deploy just the configuration.

For an existing PaletteDesk install, clone the Fedora branch into a separate directory if your current clone has local
changes. Run the installer from the new clone and log back into Hyprland. Your existing `~/.config/rice/settings.json`
is kept. On a fresh install the bar starts at the bottom, the keyboard uses Czech, and the clock uses 24-hour time
with a `dd/MM/yyyy` date. Kitty uses your account's configured login shell and prompt.

In **Settings → Appearance → Language**, choose **Čeština**, **English**, or **System default**. System default
uses Czech when the system locale is Czech and English otherwise. The setting applies to the PaletteDesk
interface. Czech translations are in [Czech.js](config/quickshell/i18n/Czech.js).

In **Settings → Themes → Theme other apps**, enable **Dark mode for Qt 6 apps** to select qt6ct's dark palette
and give native KDE apps launched from Hyprland the Breeze Dark palette. Hyprland adds a separate KDE
configuration directory, so the palette can be applied without editing the user's `kdeglobals`.
The switch also selects an installed dark icon theme, preferring Papirus Dark. Turning it off restores
the previous qt6ct icon theme. The Fedora installer includes `papirus-icon-theme-dark`.
Log in again after updating and reopen apps after changing the setting. Apps with a separate theme or Flatpak
apps may need their own settings. On Fedora the Breeze Dark scheme comes from `plasma-breeze-common`.

**Super+E** opens Dolphin if it is installed and Thunar otherwise. On Fedora the installer adds Thunar
only if Dolphin is unavailable.

**Super+1 through Super+0** selects workspaces 1–10 using the physical number row above the
letters, including on a Czech keyboard. Add **Shift** to move the active window.

### Conky on Hyprland

The Fedora 44 Conky build supports Wayland. In `~/.config/conky/conky.conf`, add or replace
these settings inside `conky.config` to draw behind application windows and above the wallpaper:

```lua
out_to_x = false,
out_to_wayland = true,
```

Keep your `alignment`, `gap_x` and `gap_y`, then restart Conky. You can use a separate file
and pass it with `conky -c FILE` if you also use Conky under X11. For an XWayland Conky with
`own_window_class = 'Conky'`, PaletteDesk provides a floating, pinned window rule.

On Fedora, startup imports the Hyprland session environment into D-Bus and systemd before starting the two desktop
portal backends and launching Quickshell. If either portal still reports a failure after login, inspect its journal:

```sh
journalctl --user -b -u xdg-desktop-portal-gtk.service -u xdg-desktop-portal-hyprland.service
```

### ReGreet login screen

PaletteDesk keeps your current display manager. The optional SDDM theme is available through
`palettedesk sddm install`. If you already use greetd and ReGreet, you can keep your existing configuration.

On Fedora 44 (x86_64), `./install.sh --regreet` also installs ReGreet from
[mystical-devil/ReGreet](https://copr.fedorainfracloud.org/coprs/mystical-devil/ReGreet/) with greetd, its Fedora
SELinux policy, and Cage. The current display manager remains active until you switch it.

- `/etc/greetd/regreet.toml` controls the dark theme, background, font and clock. If the file is
  missing, copy [the PaletteDesk example](config/regreet/regreet.toml) from the repository:
  `sudo install -m 644 config/regreet/regreet.toml /etc/greetd/regreet.toml`. Then edit it with
  `sudoedit /etc/greetd/regreet.toml`. A custom GTK stylesheet goes in `/etc/greetd/regreet.css`.
- `/etc/greetd/config.toml` tells greetd how to start the login screen. Set `command` in the existing
  `[default_session]` section, keeping the packaged greeter account and the chosen virtual terminal.

```toml
command = "dbus-run-session cage -s -mlast -d -- regreet"
```

Preview the example config from the repository while still logged in to your desktop:

```sh
regreet --demo --logs "$XDG_RUNTIME_DIR/regreet-demo.log" --config "$PWD/config/regreet/regreet.toml"
```

To use ReGreet at the next boot, disable your current display manager and enable `greetd.service`.
On a system using SDDM, run `sudo systemctl disable sddm.service` and `sudo systemctl enable greetd.service`,
then reboot. To switch back from a text console (Ctrl+Alt+F3), disable `greetd.service`, enable
`sddm.service`, and reboot.

## Install on Arch

```sh
git clone https://github.com/fruttibarr/palettedesk-shell && cd palettedesk-shell
./install.sh --dry-run      # see exactly what it would do
./install.sh                # for real
```

Options: `--yes` (no prompts), `--no-packages`, `--wallpapers` (download the theme wallpapers), `--aur` (optional AUR extras), `--firefox`
(install the Firefox theme into your default-release profile).

The installer:
- asks before running `sudo pacman -S --needed` (lists in `packages/`)
- moves anything it would replace to `~/.local/state/rice-install/backup-<time>/`
- never overwrites an existing `~/.config/rice/settings.json`
- generates colors (`set-wallpaper.sh`) and the equalizer config (`gen-eq.py`)
- never runs as root, never enables services, never touches `/etc`

It replaces these in `~/.config`: `quickshell/`, `hypr/hyprland.lua`, `matugen/`, `kitty/kitty.conf`,
`qt6ct/qt6ct.conf`; matugen then rewrites the
GTK stylesheets and the generated `*colors*` files.

Re-running is safe: identical files are skipped.

## Install on NixOS

NixOS is declarative, so the system part is a module and the per-user part is a script:

1. Import the module in your configuration (it enables the Hyprland session, PipeWire, polkit,
   NetworkManager, Bluetooth, fonts and every package the rice needs) and rebuild:
   ```nix
   imports = [ /path/to/palettedesk-shell/nixos/module.nix ];
   users.users.<you>.extraGroups = [ "ydotool" ];   # only for "middle click acts as right click"
   ```
   ```sh
   sudo nixos-rebuild switch
   ```
2. Log out and back in, then run the installer as your user:
   ```sh
   ./nixos/install-nixos.sh --dry-run
   ./nixos/install-nixos.sh
   ```
   It checks the module's pieces are in place, backs up anything it replaces, copies the config and
   generates the colors and the equalizer config. It never edits `/etc/nixos`.
   No module? `--profile` installs just the user-level packages with `nix profile add`; Hyprland,
   PipeWire and the rest still have to come from your system configuration.

The module uses `lib.mkDefault` throughout, so your own settings win. It needs nixpkgs-unstable
(Hyprland 0.57+ for the Lua config). Qt's multimedia module is added for video wallpapers, which
nixpkgs' Quickshell does not bundle.

## After installing

1. Log in to the Hyprland session, or from a TTY run `start-hyprland` (don't launch the bare `Hyprland` binary).
2. Wallpapers: put images in `~/Pictures/Wallpapers`, or run `./install.sh --wallpapers` / `scripts/fetch-wallpapers.sh` to download just the 18 wallpapers the
   built-in themes use (about 75 MB, one file each straight from its author's GitHub repo or wallhaven.cc). They belong to their
   authors and are not included in this repository; check each repo's license before reusing them.
3. Optional: install `swh-plugins` for the equalizer's real limiter.
4. Optional: Settings → Input → "Middle click acts as right click" runs a one-time ydotool setup (asks for your password).

## Default keys

Super+Space launcher, Super+Enter terminal, Super+A control center, Super+Shift+A equalizer,
Super+, settings, Super+W wallpapers, Super+V clipboard, Super+L lock, Print/Ctrl+Print screenshot/record.
All rebindable in Settings → Keybinds.

## Optional extras

- **Window switcher and overview**: `Alt+Tab` (release Alt to switch, Esc to cancel) and `Super+Tab` for a workspace overview.
- **Theme packs**: export or import a look as a `.pdtheme` file on the Themes page. Packs hold visual settings only (keybinds and commands are rejected);
  a wallpaper is included only if you state you have the right to share it.
- **Theme other apps** (off by default): btop, VS Code, Vesktop and spicetify colour files follow your wallpaper.
- **Login screen (SDDM)**: `palettedesk sddm install`, then `palettedesk sddm sync` to apply your colours and wallpaper (asks for your password via polkit).
  If it ever misbehaves, switch to a TTY (Ctrl+Alt+F3) and run `sudo palettedesk sddm uninstall`.

## Network access

The shell works offline, but a few features talk to the internet. All of them are optional:

- **Live lyrics** send the playing track's title, artist, album and length to [LRCLIB](https://lrclib.net)
  (results are cached in `~/.cache/rice/lyrics`). Remove `lyrics` from the bar layout to stop this.
- **Album-cover wallpaper** downloads the cover image from the URL your media player provides.
- **Launcher web search** (`?` prefix) opens your chosen search engine in your browser.
- **Installer:** `pacman` downloads packages; `--wallpapers` downloads 18 files from `raw.githubusercontent.com` and `w.wallhaven.cc`.

Nothing is sent anywhere else, and there is no telemetry.

## Tested on

- Arch Linux in a clean virtual machine (QEMU/KVM, software rendering, 1920x1080) with Hyprland 0.57.2
  and Quickshell 0.3.2: install, a second run, the first nine themes, the launcher, control center, equalizer,
  settings, wallpaper picker, lock screen, keybinds, notifications, and the equalizer's limiter.
- NixOS (unstable) in a clean VM: the module builds, `install-nixos.sh` and its `--profile` option run,
  Hyprland starts with no config errors, the equalizer runs with its limiter, GIF and video wallpapers animate.
- Day-to-day on a 14" laptop.

**Not tested:** the `--aur` and `--firefox` options (Arch and NixOS); NixOS on real hardware on a real profile; Wi-Fi and Bluetooth tiles with real
hardware in a fresh install; screen recording and audio output in the VM; other distributions.

## Credits

Built on the work of others:

- [Hyprland](https://hypr.land) (window manager; `hyprland.lua` started from its example config) and
  [Quickshell](https://quickshell.org) (the shell toolkit)
- [matugen](https://github.com/InioX/matugen) (wallpaper-derived colors), [cava](https://github.com/karlstav/cava)
  (audio visualizer), [cliphist](https://github.com/sentriz/cliphist), [grim](https://sr.ht/~emersion/grim/),
  [slurp](https://github.com/emersion/slurp), [wf-recorder](https://github.com/ammen99/wf-recorder),
  [ydotool](https://github.com/ReimuNotMoe/ydotool), [PipeWire](https://pipewire.org) and
  [swh-plugins](https://github.com/swh/ladspa) (the equalizer's limiter)
- [LRCLIB](https://lrclib.net) for synced lyrics
- [JetBrains Mono](https://www.jetbrains.com/lp/mono/) (Nerd Fonts build)
- Wallpapers used by the built-in themes belong to their authors and are not part of this repository; the
  download script fetches them from: AngelJumbo/gruvbox-wallpapers, Apeiros-46B/everforest-walls,
  DenverCoder1/minimalistic-wallpaper-collection, linuxdotexe/nordic-wallpapers,
  orangci/walls-catppuccin-mocha, rose-pine/wallpapers, whoisYoges/lwalpapers and elapse-d/foo-Wallpaper-Feh-Gif.
  The screenshots in this README show those wallpapers. If you are an author and want something removed, open an issue.

## Maintenance

The installer puts a `palettedesk` command in `~/.local/bin` (add that folder to your `PATH` if it isn't already):

```sh
palettedesk version            # installed version and commit
palettedesk doctor             # checks commands, services, config errors, shell memory
palettedesk update             # git pull your clone, re-run the installer (settings kept; --check to preview)
palettedesk mem --watch        # log the shell's memory every minute to ~/.local/state/rice/mem.log
palettedesk restore            # list the backups the installer made
```

If the shell ever uses a lot of memory, a notification with a **Restart shell** button appears (limit in
Settings > Behavior > Shell health, default 1500 MB, 0 turns it off). Nothing restarts without you.
If a wallpaper isn't animating, `qs ipc call shell wallState` says why.

## Uninstall

```sh
palettedesk uninstall --dry-run   # see exactly what would happen
palettedesk uninstall             # remove what the installer put down, restore your previous config
palettedesk uninstall --purge     # ...and also delete your settings, saved themes and caches
```

Files you edited after installing are moved to a backup instead of being deleted, and your original config is
restored from the installer's backup. `--system` also undoes the one-time ydotool setup (it prints the sudo
commands). On NixOS, also remove the `nixos/module.nix` import and rebuild.

## Development

```sh
python3 tests/lint-settings.py     # settings, theme keys, Hyprland mappings and IPC targets stay in sync
tests/vm/arch-vm.sh up             # disposable Arch VM (QEMU/KVM); see the script header for push/install/hypr/shot
tests/soak.sh -n 100 FILE...       # cycle wallpapers and popups and sample the shell's memory
```

CI runs the lint, shellcheck, Lua/Python syntax checks, an Arch install, uninstall and a NixOS evaluation
(`.github/workflows/ci.yml`). Run `palettedesk doctor` first when reporting a bug.

## Layout

```
install.sh            installer
LICENSE               MIT
nixos/                NixOS module, installer and a test VM definition
packages/             pacman.txt, optional.txt, aur.txt
config/               files copied into ~/.config
scripts/              fetch-wallpapers.sh, palettedesk (the maintenance command)
tests/                settings lint, VM harness, soak test
.github/workflows/    CI
```

## License

[MIT](LICENSE) for the code and configuration in this repository. Third-party software and wallpapers keep
their own licenses.
