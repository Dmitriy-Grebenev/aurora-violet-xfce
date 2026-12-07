# Aurora Violet XFCE

**English** · [Русский](README.ru.md)

A dark violet full-width top bar for XFCE 4.20: auto-hide, a teal accent line, and expressive typography. Includes **Work / Wow** modes and an optional LightDM greeter.

This is not just a screenshot pack: it is a **theme pack** with a GTK theme, xfwm4, fonts, wallpaper, panel, terminal, and an installer with rollback.

![Panel](docs/panel.png)

## Quick install

```bash
git clone https://github.com/Dmitriy-Grebenev/aurora-violet-xfce.git
cd aurora-violet-xfce
bash install.sh          # asks about dependencies
# or
bash install.sh --yes    # no prompts; dependencies via pacman/yay
```

`install.sh`:

1. checks XFCE and dependencies; with `--yes` it installs missing packages via `deps.sh` (`pacman`/`apt`/`dnf`/`zypper`);
2. backs up the current settings to `~/.local/state/aurora-violet/`;
3. extracts the `Orchis-Aurora` theme, fonts, and wallpaper;
4. applies the panel, clock, terminal, wallpaper, and `aurora-mode`;
5. restarts the panel and desktop.

Rollback:

```bash
bash uninstall.sh
```

## Dependencies

Required:

- XFCE 4.20 / GTK 3;
- `xfce4-panel`, `xfwm4`, `xfdesktop`, `xfconf`, `xfce4-terminal`;
- `tar` and `zstd` — to unpack the assets;
- `picom` — for Wow mode;
- `xfce4-docklike-plugin`, `xfce4-whiskermenu-plugin`, `xfce4-pulseaudio-plugin`, `xfce4-battery-plugin`.

Icons and cursor are **not** included in the repository — they are large and distributed separately:

```bash
# Arch / Manjaro; package names may vary
yay -S tela-circle-icon-theme bibata-cursor-theme
```

Or place them manually:

```text
~/.icons/Tela-circle-purple
~/.icons/Bibata-Modern-Ice
```

The install still works without them — XFCE falls back to another theme, but the look will be different. `install.sh --yes` tries to install them where possible (AUR on Arch).

The repository is about 2–3 MB: the theme and fonts are stored as compressed `assets/*.tar.zst`; icons and cursor are separate dependencies.

### Supported distributions

`deps.sh` detects the package manager and installs the core XFCE packages on:

- **Arch / Manjaro / EndeavourOS / Garuda / CachyOS** — `pacman`; docklike/icons via AUR (`yay`/`paru`);
- **Debian / Ubuntu / Linux Mint / Pop!_OS / Zorin / Kali** — `apt`;
- **Fedora / Nobara / RHEL / Rocky / AlmaLinux** — `dnf`; EPEL may be required on the RHEL family;
- **openSUSE Leap / Tumbleweed / SLES** — `zypper`.

```bash
bash deps.sh --check   # show what is missing
bash deps.sh --yes     # install available packages
```

`install.sh` calls `deps.sh` automatically; use `--no-deps` to skip it. Optional components that are not in the official repositories — often `xfce4-docklike-plugin`, Tela, Bibata — are reported with manual links. Without docklike, `apply-user.sh` falls back to a regular tasklist. Tela/Bibata may live in `~/.icons` or `/usr/share/icons`; XFCE finds them by name either way.

Other distributions: install the XFCE dependencies manually; `install.sh` still extracts the theme/fonts and applies the settings. The greeter script is specific to the **LightDM GTK greeter**; GDM/SDDM are not covered.

## What's inside

- `deps.sh` — dependency detection for Arch, Debian/Ubuntu, Fedora/RHEL, openSUSE;
- full-width panel, dark violet `#0D0620`, no gradient;
- auto-hide: slides away and appears when the pointer reaches the top edge;
- teal bottom line continues under every plugin;
- fonts: **Tektur** (UI), **Unbounded** (headings), **Rubik Glitch** (clock), **Cascadia Code** (mono/terminal), **Onest** (fallback) — packed in `assets/fonts.tar.zst`;
- **Orchis-Aurora** theme (GTK3/4 + xfwm4) — packed in `assets/theme.tar.zst`;
- wallpaper `violet-aurora.jpg`;
- **Work / Wow** modes on `Super+Shift+W`;
- optional LightDM greeter;
- experimental `xfce4-panel` and battery patches — separate, not applied by default.

## Portable deployment

Build a portable archive (theme and fonts are already included as compressed assets):

```bash
bash pack.sh
# dist/aurora-violet-theme-YYYYMMDD.tar.gz (~2 MB)
```

On another device:

```bash
tar -xzf aurora-violet-theme-*.tar.gz
cd aurora-violet-theme-*
bash install.sh
```

The installer adapts the panel position to the screen width via `xrandr` (fallback: 1920). Icons/cursor still need to be installed separately, as described above.

## Manual install

If you do not need the backup/installer flow:

```bash
# the theme must be present in ~/.themes/Orchis-Aurora
bash apply-user.sh
```

`apply-user.sh` installs fonts to `~/.local/share/fonts/aurora`, copies `gtk-3.0.css`/`gtk-4.0.css`, and configures the panel, docklike, clock, terminal, wallpaper, and `aurora-mode`.

## Panel

```bash
# width: 100 = full width
xfconf-query -c xfce4-panel -p /panels/panel-0/length -s 100

# color #0D0620 = 13,6,32
xfconf-query -c xfce4-panel -p /panels/panel-0/background-rgba \
  -t double -s 0.051 -t double -s 0.024 -t double -s 0.125 -t double -s 1.0

# auto-hide: 2 = always
xfconf-query -c xfce4-panel -p /panels/panel-0/autohide-behavior -s 2
```

The teal line:

```css
#XfcePanelWindow {
    border-bottom: 1px solid rgba(94, 234, 212, 0.28);
}
#XfcePanelWindowWrapper {
    border-bottom: 1px solid rgba(94, 234, 212, 0.28);
}
```

The second rule is needed because XFCE 4.20 external plugins live in separate wrapper windows and would otherwise cover the line.

## Work / Wow

```bash
aurora-mode work     # xfwm compositor, no blur
aurora-mode wow      # picom: blur, rounded corners, shadows
aurora-mode toggle   # switch
```

The `Super+Shift+W` shortcut is configured in `apply-user.sh`. Picom config: `picom.conf`.

## Greeter (optional)

```bash
pkexec bash update-greeter.sh
```

The script installs Tektur, copies the theme and wallpaper to system directories, and edits `/etc/lightdm/lightdm-gtk-greeter.conf`. Back up the greeter config first.

## Patches (experimental)

In `patches/`:

- `xfce4-panel-4.20.8-aurora.patch` — transparent wrapper windows, inset for external plugins, rounded shape mask for the panel;
- `xfce4-battery-plugin-1.2.0-inset.patch` — padding for the battery plugin.

They are **not applied** by the installer above. This is a research branch: removing the background from XEmbed tray icons and getting a perfect line is still not fully solved. See `patches/README.md`.

## Screenshots

- `docs/panel.png` — the final panel;

## Licenses

- scripts and configs — MIT, see `LICENSE`;
- `Orchis-Aurora` theme — GPL, `COPYING` is inside `assets/theme.tar.zst`;
- fonts — SIL OFL 1.1, licenses are inside `assets/fonts.tar.zst`;
- Tela icons and Bibata cursor are installed separately under their authors' licenses;
- wallpaper — check the source image terms before public redistribution.

## Credits

Evil Martians (Tektur, Unbounded, Rubik Glitch), Onest, Cascadia Code, Orchis theme, Tela Circle, Bibata, XFCE.
