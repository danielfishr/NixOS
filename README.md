# NixOS configuration

Configurations for the `utm-on-mac14` ARM64 UTM virtual machine and the
`g14` x86_64 laptop.

## File structure

[flake.nix](flake.nix) selects the [G14](hosts/g14/configuration.nix) or
[UTM](hosts/utm-on-mac14/configuration.nix) configuration. Both hosts import
[modules/common.nix](modules/common.nix). Start there for changes that should
reach both machines, or follow the imports in a host's `configuration.nix`
for changes specific to that machine.

```text
.
├── flake.nix                 Inputs, hosts, primary user and development shells
├── flake.lock                Pinned input revisions shared by both hosts
├── hosts/
│   ├── g14/                  Laptop hardware, services and desktop
│   └── utm-on-mac14/         VM hardware, SPICE integration and Waybar
├── modules/                  NixOS modules imported by the hosts
├── config/
│   ├── dms/                  Initial G14 bar and dock settings
│   ├── hypr/                 Shared Hyprland Lua and Bash window switcher
│   ├── nvim/                 Neovim startup Lua
│   ├── spelling/             Python spelling suggestions for G14
│   └── waybar/               UTM bar layout and CSS
├── packages/                 Codex CLI, HyprEmoji and Rider definitions
├── scripts/                  Shared build, apply and lock-file scripts
├── AGENTS.md                 Rules for maintaining shortcut documentation
└── .agents/skills/           Read-only G14 package update audit
```

The root scripts `build-<host>.sh`, `apply-<host>.sh`, `create-lock-<host>.sh`
and `update-lock-<host>.sh` pass the host name to the matching script in
[scripts/](scripts/). An update changes the shared lock file and applies the
selected host.

### Where to make changes

Each host directory contains `configuration.nix` for imports, hostname and
`system.stateVersion`, `hardware-configuration.nix` for detected hardware and
filesystems, and `hyprland.lua` for host-specific display and session settings.

| Area | Shared files in [modules/](modules/) | G14 additions in [hosts/g14/](hosts/g14/) |
| --- | --- | --- |
| Boot and system maintenance | `boot.nix`, `nix.nix` | `laptop.nix` for graphics and power management |
| Account, locale and shell | `users.nix`, `locale.nix`, `shell.nix` | `keyboard.nix` for keyd remapping |
| Desktop and shortcuts | `desktop.nix`, `hyprland.nix` | `desktop.nix` for DMS and desktop apps, `dms-binds.lua` for bindings |
| Applications and development | `applications.nix`, `development.nix`, `neovim.nix` | `development.nix` for Docker, GitHub CLI and the Codex CLI override |
| Networking | `networking.nix` | `networking.nix` for iwd, Tailscale and the Wi-Fi menu |
| Services and gaming | — | `services.nix` for Immich, Redis and Cockpit, `gaming.nix` for Steam and controllers |

G14 also imports [modules/spelling.nix](modules/spelling.nix) directly.
UTM configures its VM services and loads the [Waybar files](config/waybar/)
in its host configuration.

## Repository maintenance

Run `nix develop` on either host for nixfmt, Statix, deadnix, ShellCheck,
shfmt, StyLua, Ruff and nvd. To check the configurations and window switcher
without activating either host, run:

```sh
nix flake check --all-systems --no-build
nix develop -c shellcheck -s bash config/hypr/window-switcher.sh
```

The shared account name and Git email live in `primaryUser` in `flake.nix`.
Each host keeps its own installation compatibility setting in
`hosts/<host>/configuration.nix` (`system.stateVersion`).

Both hosts run weekly Nix garbage collection with `--delete-older-than 30d`.
This removes old profile generations and unreferenced store paths.
The systemd-boot menu lists up to 15 NixOS generations. This limit does
not guarantee that 15 generations survive garbage collection.

## Apply

After adding the configuration files to Git, create and commit the lock file so
every rebuild uses the same Nixpkgs revision:

```sh
git add flake.nix hosts
./create-lock-utm-on-mac14.sh
git add flake.lock
```

Build the configuration without activating it:

```sh
./build-utm-on-mac14.sh
```

Apply the configuration:

```sh
./apply-utm-on-mac14.sh
```

## Neovim

The managed Neovim installation loads `config/nvim/init.lua`, followed by the
current user's `~/.config/nvim/init.lua` or `init.vim` when present. Apply
changes to the managed example with:

```sh
./apply-utm-on-mac14.sh
```

It prints `Hello world` when Neovim starts.

## Codex

The system includes both the Codex CLI and the Linux desktop app for the
selected host architecture. Run
`codex` in a terminal, or launch **ChatGPT Community** from the application launcher. The desktop
package uses OpenAI's signed Linux application payload.

Both hosts use the `codex-desktop-linux` input pinned in `flake.lock`. Run
`nix flake update codex-desktop-linux` to update the desktop app independently.

The G14 pins Codex CLI 0.180.0 in `packages/codex-cli.nix`. To update it,
change the version and archive hash together. The package checks the installed
CLI version during the build. The VM uses the CLI from Nixpkgs.

## G14 development and remote access

Docker is enabled on the G14. The `dan` account belongs to the `docker` group.
Log out and back in after the first rebuild to pick up the new group membership.
Run `docker info` to check access.

The G14 sets `dan` as the Tailscale operator. Run `tailscale up` to sign in
and `tailscale systray` to open the system tray menu. From a device allowed
by the tailnet policy, connect over Tailscale SSH with `ssh dan@g14` or use
the G14’s Tailscale IP. The G14 provides `/usr/bin/uname` so ChatGPT on iOS
can identify the host during its SSH check.

The G14 firewall allows TCP port 3000 on `tailscale0`. To reach a development
server over the tailnet, have it listen on the G14’s Tailscale IP and port 3000.

## Browsers and independent updates

Both hosts include Chromium (the open-source browser, not Google Chrome) and
LibreWolf. Launch them from the application launcher or run `chromium` / `librewolf` in a terminal.
Firefox remains available.

Each browser uses its own Nixpkgs input pinned in `flake.lock`:

| Browser | Input | Update command |
| --- | --- | --- |
| Chromium | `chromium-nixpkgs` | `nix flake update chromium-nixpkgs` |
| LibreWolf | `librewolf-nixpkgs` | `nix flake update librewolf-nixpkgs` |

These inputs track `nixos-26.05`. Updating one selects the browser version
available on that branch and its dependencies, while leaving the other browser,
the main `nixpkgs` input and the Codex desktop input pinned. A branch update does
not necessarily contain a new browser version. Do not add `follows = "nixpkgs"`
to these inputs, since that would tie their updates to the system again.

For example, update only Chromium, review the lock change, build and apply on
the G14:

```sh
nix flake update chromium-nixpkgs
git diff -- flake.lock
./build-g14.sh
./apply-g14.sh
git add flake.lock
git commit -m "Update Chromium package pin"
```

For LibreWolf, use `nix flake update librewolf-nixpkgs` instead. To update both
browsers together without updating other inputs:

```sh
nix flake update chromium-nixpkgs librewolf-nixpkgs
```

On the Mac VM, use `./build-utm-on-mac14.sh` and `./apply-utm-on-mac14.sh`.
The pins are shared by both hosts; rebuild each host to use the updated browsers.
The existing `update-lock-*.sh` scripts update all inputs and apply the system,
so use the targeted commands above for browser-only updates. Nix documents
[selective input updates](https://nix.dev/manual/nix/latest/command-ref/new-cli/nix3-flake-update).

## Rider

Both hosts install Rider 2026.3.2.1 using `packages/rider.nix`. This pins the
official JetBrains Linux downloads and checksums independently of the system
Nixpkgs revision while retaining Nixpkgs' Rider packaging and runtime setup.
The native Microsoft authentication broker now links against WebKitGTK 4.1
and libsoup 3.
To update Rider, change its version, build number and both architecture hashes
in that file using the
[JetBrains release API](https://data.services.jetbrains.com/products/releases?code=RD&latest=true&type=release).
Add the package file to Git before rebuilding the flake:

```sh
git add packages/rider.nix modules/development.nix README.md
./build-g14.sh
./apply-g14.sh rider-update
```

## Video player and file manager

Both hosts include mpv for video playback and Nautilus (Files) as the graphical
file manager. Open Files with `Super+E` or launch `nautilus` from a terminal.
GVfs provides support for trash, removable drives and network locations.

To play a video:

```sh
mpv /path/to/video.mp4
```

In mpv, Space toggles pause, Left/Right seek, `f` toggles fullscreen and `q`
quits. The player also provides mouse controls over the video.

The G14 also includes Jellyfin Desktop (`pkgs.jellyfin-desktop`). Launch
Jellyfin Desktop from the application launcher and enter your Jellyfin server address to connect.

## Hyprland

Both hosts use Hyprland with the dwindle layout, a British keyboard and natural
scrolling. Nix combines [shared Lua](config/hypr/hyprland.lua) with the
[G14](hosts/g14/hyprland.lua) or [UTM](hosts/utm-on-mac14/hyprland.lua)
configuration. See [Shortcuts](#shortcuts) for the complete binding list.

### G14 desktop

[Dux Modular Shell](https://duxlabs.dev/docs/dms/overview) (DMS) provides the
G14 login screen through [Dux Greeter](https://github.com/duxlabs-dev/dux-greeter)
(`dms-greeter`). Before login, greetd launches the greeter under Hyprland
using the primary user's DMS settings, colours and wallpaper when available.
After login, DMS starts with the Hyprland desktop. UTM keeps LightDM.

The [G14 desktop module](hosts/g14/desktop.nix) replaces LightDM with greetd.
Save your work before switching display managers. To make the change on the
next boot, run `sudo nixos-rebuild boot --flake .#g14` and reboot. If login
fails, select the previous NixOS generation in the boot menu.

| Function | Provider on G14 | Shortcut or access |
| --- | --- | --- |
| Login screen | DMS Greeter via greetd | At startup and after logout |
| Window placement, focus and workspaces | Hyprland | `Super+H/J/K/L`, `Super+1–9` or `Super+0`, [window controls](#windows-and-layout) |
| Workspace overview | DMS Hyprland overview | `Super+W` |
| Switch desktops | Hyprland | Three-finger horizontal swipe or `Super+Tab` / `Super+Shift+Tab` |
| Find an open window by title | hypr-window-switcher and Fuzzel | `Super+S` |
| Launch apps and search | DMS Spotlight | `Super+Space` or `Super+D` |
| Top bar, focused window, tray and clock | DMS Bar | `Super+B` toggles the first bar |
| Dock and running apps | DMS Dock | Move to the bottom edge or open Settings → Dock |
| Desktop preferences and window rules | DMS Settings and Hyprland | `Super+,` |
| Keyboard, mouse and trackpad | Hyprland and libinput | `Super+,` → Input |
| Caps Lock and Ctrl+M remapping | keyd | [System-wide mappings](#caps-lock-and-control-g14) |
| Monitor layout, scaling and display profiles | DMS and Hyprland | `Super+,` → Displays, with wdisplays available separately |
| Display brightness | DMS and brightnessctl | `Super+G` or brightness keys |
| Battery indicator | DMS and UPower | Top bar shows the charge percentage and charging state |
| Control Centre and power profiles | DMS and power-profiles-daemon | `Super+G` |
| Wi-Fi and wired networking | DMS, NetworkManager and iwd | `Super+G` or [iwmenu](#wi-fi-menu-iwmenu) |
| Bluetooth pairing | DMS and BlueZ | `Super+G` or Blueman |
| Sound output, microphone and mixing | DMS and PipeWire | `Super+M` opens output controls, `Super+G` for inputs, launch pwvucontrol for advanced routing |
| Playback and volume | DMS, playerctl and wpctl | [Hardware keys](#hardware-keys) |
| Notification Centre and history | DMS | `Super+Shift+N` toggles the centre, `Super+X` dismisses the latest notification |
| Lock screen and idle preferences | DMS | `Super+Alt+L` locks, `Super+,` for idle settings |
| Appearance, app themes and cursor | DMS, Matugen and Hyprland | `Super+,` → Appearance. App support varies |
| Wallpaper | DMS wallpaper browser | `Super+Y` |
| Resource monitoring | DMS system monitor and btop | Open the monitor in DMS or run `btop` |
| Screenshots | grim, slurp and wl-clipboard | `Print` for a region, `Super+Print` for all displays |
| Files and terminal | Nautilus and Kitty | `Super+E` and `Super+Return` |
| Emoji and British spelling | HyprEmoji and Aspell with Rofi | `Super+.` and `Super+C` |
| Local administration | Cockpit | `Super+;` |

On G14, Nix copies [the default DMS settings](config/dms/settings.json) to
`~/.config/dms/settings.json` only if the file is absent. The defaults include
a top bar and a compact, auto-hiding bottom dock. The bar shows the focused
window title. File and Edit menus stay inside applications.

The main Lua file is a Nix-managed symlink. DMS can save changes under
`~/.config/hypr/dms/` for colours, outputs, layout, animations, cursor, input,
extra shortcuts and window rules. These files load after the repository defaults
and survive rebuilds. Back up both directories to carry personal settings to a
new installation. The [G14 shortcut preset](hosts/g14/dms-binds.lua)
provides the base for DMS overrides in `binds-user.lua`. It replaces upstream
shortcuts to preserve the existing workspace and window controls. Avoid
`dms setup`, which replaces the main configuration. See the [upstream integration guide](https://duxlabs.dev/docs/dms/compositors).

### UTM desktop

Mako handles UTM notifications. To dismiss all notifications from a terminal,
run `makoctl dismiss --all`.

Waybar starts hidden and overlays windows when shown, so it reserves no screen
space and toggling it does not resize windows. UTM uses the settings
in `config/waybar/config.jsonc` and `config/waybar/style.css`. The bar displays
workspaces, the date/time, CPU and memory usage, network status, volume, battery
status (where available), and a system tray. Clicking the volume opens
pwvucontrol, right-clicking it toggles mute, and scrolling over it adjusts the
volume in 5% steps. Battery colours indicate low charge; they do not send
notifications.

After changing the configuration, rebuild and start a new Hyprland session.
Add new files under `config/waybar/` to Git before rebuilding with the flake.

To label the generated boot entry:

```sh
sudo nixos-rebuild switch --flake .#utm-on-mac14 --impure
```

with `NIXOS_LABEL` set in the root environment, for example:

```sh
sudo NIXOS_LABEL=utm-sharing nixos-rebuild switch --flake .#utm-on-mac14 --impure
```

## Shortcuts

`Super` means the Windows key. `Hyper` means holding `Ctrl+Shift+Alt+Super`
together; no dedicated Hyper key is configured. Letter keys below do not need
Shift unless it is explicitly listed. Shortcuts apply to both hosts unless a host is specified.
The [G14 desktop table](#g14-desktop) groups the same bindings by function.

### Applications and session

On G14, DMS Greeter appears automatically at startup and after logout.
It has no dedicated shortcut. `Super+Alt+L` locks the current session.

Bun and Node.js are command-line tools on both hosts. Neither has a configured shortcut.

| Shortcut | Action |
| --- | --- |
| `Super+Return` | Open Kitty |
| `Super+D` | Open DMS Spotlight (G14) or Fuzzel (UTM) |
| `Super+S` | Fuzzy switch to an open app/window |
| `Super+E` | Open Files |
| `Super+M` | Open DMS audio output controls (G14) or pwvucontrol (UTM) |
| `Super+Space` | Open DMS Spotlight (G14 only) |
| `Ctrl+N` | Select the next result in DMS Spotlight (G14 only) |
| `Ctrl+P` | Select the previous result in DMS Spotlight (G14 only) |
| `Super+,` | Focus or toggle DMS Settings (G14 only) |
| `Super+G` | Toggle Control Centre (G14 only) |
| `Super+Y` | Toggle the wallpaper browser (G14 only) |
| `Super+Alt+L` | Lock the session with DMS (G14 only) |
| `Super+Shift+E` | Exit Hyprland |
| `Super+.` | Open HyprEmoji (G14 only) |
| `Super+;` | Open the local Cockpit webpage (G14 only) |

On both hosts, Zsh suggests commands from history as you type in Kitty or
another terminal. Press `Up` for older commands starting with what you typed
and `Down` for newer matches. The faded suggestion is excluded from the search.
With an empty command line, the arrows browse the full history.

HyprEmoji opens in a floating window. If it appears partly off-screen, hold
`Super` (the Windows key), then left-click and drag anywhere inside the window
to move it back into view. Hold `Super` and right-click and drag to resize it.

Jellyfin Desktop is installed on the G14 and can be launched through Spotlight
with `Super+D`. No dedicated Jellyfin shortcut is configured.

Immich Server is installed on the G14 without a dedicated keyboard shortcut.
Open Cockpit with `Super+;` and search for `immich` under **Services** to
control it.

Docker, Tailscale and Tailscale SSH have no dedicated keyboard shortcuts.
See [G14 development and remote access](#g14-development-and-remote-access).

GitHub CLI is installed on the G14 without a dedicated keyboard shortcut. Run
`gh auth login` in a terminal to authenticate it.

iwmenu is installed on the G14 as **Wi-Fi Networks** in Spotlight (`Super+D`).
No dedicated Wi-Fi shortcut is configured, so the available shortcuts below
are unchanged.

### Windows and layout

| Shortcut | Action |
| --- | --- |
| `Super+Q` | Close the active window |
| `Super+O` | Focus the previously selected window |
| `Super+F` | Toggle fullscreen |
| `Super+V` | Toggle floating mode |
| `Super+P` | Toggle pseudotiling |
| `Super+Shift+J` | Toggle the active dwindle split direction |
| `Super` + left-button drag | Move a window |
| `Super` + right-button drag | Resize a window |

### Focus and workspaces

| Shortcut | Action |
| --- | --- |
| `Super+Left` or `Super+H` | Focus the window to the left |
| `Super+Down` or `Super+J` | Focus the window below |
| `Super+Up` or `Super+K` | Focus the window above |
| `Super+Right` or `Super+L` | Focus the window to the right |
| `Super+1` through `Super+9` | Switch to workspace 1 through 9 |
| `Super+0` | Switch to workspace 10 |
| `Super+F1` through `Super+F9` | Move the active window to workspace 1 through 9 |
| `Super+F10` | Move the active window to workspace 10 |
| `Super+W` | Toggle DMS workspace overview (G14 only) |
| `Ctrl+N` | Focus the next workspace in the overview (G14 only) |
| `Ctrl+P` | Focus the previous workspace in the overview (G14 only) |
| `Enter` or `Ctrl+M` | Close the overview and stay on the selected workspace (G14 only) |
| Three-finger horizontal swipe | Switch workspaces (G14 only) |
| `Super+Tab` | Next existing workspace |
| `Super+Shift+Tab` | Previous existing workspace |

### Bar and notifications

| Shortcut | Action |
| --- | --- |
| `Super+B` | Toggle the first DMS bar (G14) or Waybar (UTM) |
| `Super+X` | Dismiss the latest notification in DMS (G14) or Mako (UTM) |
| `Super+Shift+N` | Toggle Notification Centre (G14 only) |

### Screenshots

| Shortcut | Action |
| --- | --- |
| `Print` | Select an area and copy its screenshot to the clipboard |
| `Super+Print` | Copy all outputs as one screenshot to the clipboard |

Screenshots are not saved to files.

### Hardware keys

These require no Super modifier and also work while the session is locked.

| Shortcut | Action |
| --- | --- |
| `XF86AudioRaiseVolume` | Raise volume by 5%, capped at 100%; repeats on hold |
| `XF86AudioLowerVolume` | Lower volume by 5%; repeats on hold |
| `XF86AudioMute` | Toggle output mute |
| `XF86AudioPlay` | Toggle media play/pause |
| `XF86AudioNext` | Next media track |
| `XF86AudioPrev` | Previous media track |
| `XF86MonBrightnessUp` | Raise display brightness by 5%; repeats on hold |
| `XF86MonBrightnessDown` | Lower display brightness by 5%; repeats on hold |

### Spelling suggestions (G14)

| Shortcut | Action |
| --- | --- |
| `Super+C` (correct) | Copy the selected word and show Aspell `en_GB` spelling suggestions in Rofi |

Select a single word, press and release `Super+C`, choose a suggestion, then
paste it over the selected word. The command sends `Ctrl+C` to the focused app
(`Ctrl+Shift+C` in supported terminals, including Kitty) and waits for a fresh
clipboard update before opening Rofi. Apps with custom copy shortcuts may not
work. Escape leaves the copied selection on the clipboard without applying a
suggestion. No automatic pasting or background keyboard monitoring is used.
After applying the configuration, run `hyprctl reload` or start a new Hyprland
session to activate the binding.

### Available Super shortcuts

| Host | Unassigned Super letters |
| --- | --- |
| Both | `A`, `I`, `N`, `R`, `T`, `U`, `W`, `Z` |
| UTM only, in addition | `C`, `G`, `Y` |

`Super+N` remains free. For `Super+Shift` plus a letter, both hosts use
`E` (exit) and `J` (toggle split). G14 also uses `N` (Notification Centre).
All other shifted letters are unassigned in the repository.

Hyper (`Ctrl+Shift+Alt+Super`) is a different modifier combination. Hyprland
has no configured Hyper bindings. However, keyd's `Ctrl+M` to Return mapping
means `Hyper+M` should not be treated as an available literal M chord.
The availability table above is specifically for Super (the Windows key).
Individual applications can define additional keys; this audit covers
compositor bindings and the checked-in keyd mappings.

### Caps Lock and Control (G14)

These system-wide keyd mappings also work outside Hyprland.

| Shortcut | Action |
| --- | --- |
| Tap Caps Lock alone | Escape |
| Hold Caps Lock with another key | Control + that key |
| `Ctrl+M` or `Caps Lock+M` | Return; overrides Control+M |

## G14

### Cockpit

Cockpit's socket starts automatically at boot and launches the web service on
demand. Press `Super+;` to open `http://localhost:9090` in the default browser,
then sign in as `dan`. Local HTTP and HTTPS origins are allowed; HTTPS uses a
locally generated certificate. The page listens only on the G14's loopback
addresses.

Use **Services** to start, stop or restart services and inspect their logs.
Search for `immich` to control `immich-server` and `immich-machine-learning`.
Keep permanent service configuration and boot settings in NixOS configuration.
After rebuilding, reload Hyprland or start a new session to activate the shortcut.

### Immich Server

The G14 keeps the working NixOS 26.05 base and graphics stack, with supported
Immich and Redis supplied by a separate NixOS 26.11 package pin. Redis stays on
that version to read the database written by the earlier 26.11 generation.
It runs Immich Server
with its managed PostgreSQL database, Redis cache and machine-learning service. It listens on
port 2283 and is available to other devices on the local network at
`http://<g14-address>:2283`. Immich stores its library and generated data under
`/var/lib/immich`.

Immich starts automatically at boot. Open Cockpit with `Super+;`, select
**Services**, and search for `immich`. Start, stop or restart both
`immich-server.service` and `immich-machine-learning.service` there;
PostgreSQL and Redis remain managed system services.

### Aspell and Rofi

The G14 installs Aspell with the English dictionaries, Rofi with Wayland support,
and the `spelling-suggestions` command using `modules/spelling.nix`.
The dictionary is British English (`en_GB`), set in `/etc/aspell.conf` and
explicitly selected by `config/spelling/suggestions.py`.

See [Spelling suggestions](#spelling-suggestions-g14) for the `Super+C` workflow.
The selected word is copied automatically; suggestions are generated locally
and the chosen replacement is copied to the clipboard for pasting. Cancelling
or finding no suggestions leaves the copied word on the clipboard.
HyprCorrect's daemon, package, configuration and `input` group
requirement have been removed from the system configuration.

Stage the new files before building with the Git flake:

```sh
git add -A -- modules config packages hosts/g14 README.md
./build-g14.sh
./apply-g14.sh spelling
```

Log out and back in after applying to load the new binding and drop the old
`input` group membership. User-local HyprCorrect preferences are not deleted.

### Wi-Fi menu (iwmenu)

The G14 includes [iwmenu](https://github.com/e-tho/iwmenu), using the existing
Fuzzel launcher. NetworkManager uses iwd for Wi-Fi; NetworkManager continues
to manage IP addresses, DNS and wired connections. The Mac VM retains its
existing networking backend.

Use Control Centre (`Super+G`) for everyday connections. For the standalone
menu, open **Wi-Fi Networks** from Spotlight with `Super+D`, or run:

```sh
iwmenu --launcher fuzzel
```

Type to filter the menu, use the arrow keys to select an entry and press Enter.
Select the wireless adapter if prompted, then select a network and follow the
connection/password prompts. Escape closes the current menu. For menus that
remain open after actions and go back on Escape, use:

```sh
iwmenu --launcher fuzzel --interactive
```

The menus also expose available device and saved-network actions. Run iwmenu
as your normal user, not with sudo; `dan` already belongs to `wheel`, which the
NixOS iwd package permits to access its D-Bus interface.

If no adapter appears, check the service and wireless block state:

```sh
systemctl status iwd NetworkManager
rfkill list
```

### Hardware

The checked-in hardware configuration contains this GA401QM laptop's generated
filesystem UUIDs and boot modules. Model-specific settings in
`hosts/g14/laptop.nix` enable AMD graphics and microcode, NVIDIA RTX 3060 open
kernel modules with PRIME offload and power management, ASUS controls, SSD TRIM
and keyboard fixes. The configuration no longer imports files from `/etc/nixos`.

The desktop normally uses the AMD GPU. To run an application on the RTX 3060:

```sh
nvidia-offload <command>
```

Use `asusctl` for ASUS controls and `powerprofilesctl` to select a power profile.
On the G14, keyd maps Caps Lock to Escape when tapped alone and Control when
held with another key. Ctrl+M and Caps Lock+M send Return. These mappings apply
to all keyboards and work outside Hyprland as well.
The GPU addresses were verified on this machine. Hardware settings follow the
[upstream GA401 profile](https://github.com/NixOS/nixos-hardware/blob/master/asus/zephyrus/ga401/default.nix).

Add the new modules and scripts to Git before using the flake:

```sh
git add flake.nix modules hosts scripts *.sh
./create-lock-g14.sh
./build-g14.sh
./apply-g14.sh
```

To update the shared lock file, validate the selected host and apply it:

```sh
./update-lock-g14.sh
```

The Mac scripts continue to target `utm-on-mac14`. Both sets of scripts
use the same implementations under `scripts/` and the same `flake.lock`.
Update scripts evaluate only their selected host before applying it, so Mac
updates validate the Mac configuration independently. G14 display settings
use the preferred mode and automatic scale instead of the UTM virtual outputs.
