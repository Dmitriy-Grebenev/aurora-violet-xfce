# Experimental XFCE patches

These patches are **not** applied by `apply-user.sh`. They are a research branch
for making external panel plugins stop painting their own backgrounds and stop
overflowing the panel capsule.

## Patches

### `xfce4-panel-4.20.8-aurora.patch`

Target: `xfce4-panel 4.20.8` (tag `xfce4-panel-4.20.8`).

Contains:

- `wrapper/wrapper-plug-x11.c`: wrapper windows become app-paintable, their
  `GdkWindow` background is made transparent, and the wrapper CSS provider is
  raised above user CSS with a transparent `*` rule;
- `panel/panel-window.c`: external plugin wrappers are inset by 10 px and the
  panel window gets a rounded shape mask;
- `wrapper/main.c`: extra vertical margins for the embedded plugin widget;
- `plugins/systray`: vertical margins for tray sockets and status-notifier
  buttons.

Status: the panel gradient becomes continuous and Falkon/actions stop piercing
the capsule, but raw XEmbed tray icons (e.g. Bluetooth/AmneziaVPN) can still
paint an opaque tile. Not ready for an upstream MR without more work on the
systray socket/clip path.

### `xfce4-battery-plugin-1.2.0-inset.patch`

Target: `xfce4-battery-plugin 1.2.0`.

Adds a larger container border and limits the progress bar to the inset area so
the battery bar does not reach the panel edges.

## Build and test locally

```bash
git clone --branch xfce4-panel-4.20.8 \
  https://github.com/xfce-mirror/xfce4-panel.git xfce4-panel-src
cd xfce4-panel-src
git apply ../patches/xfce4-panel-4.20.8-aurora.patch

export PATH="$HOME/.local/bin:$PATH"
meson setup build --prefix="$HOME/xfce-aurora/patched-panel" \
  -Dintrospection=false -Dvala=disabled -Dwayland=disabled -Dgtk-doc=false \
  -Dbuildtype=release
meson compile -C build
meson install -C build
```

Battery plugin:

```bash
git clone --branch xfce4-battery-plugin-1.2.0 \
  https://github.com/xfce-mirror/xfce4-battery-plugin.git xfce4-battery-plugin-src
cd xfce4-battery-plugin-src
git apply ../patches/xfce4-battery-plugin-1.2.0-inset.patch
meson setup build --prefix="$HOME/xfce-aurora/patched-panel" -Dbuildtype=release
meson compile -C build
meson install -C build
```

Run the patched panel without touching system files:

```bash
export LD_LIBRARY_PATH="$HOME/xfce-aurora/patched-panel/lib"
export XDG_DATA_DIRS="$HOME/xfce-aurora/patched-panel/share:/usr/local/share:/usr/share"
pkill -x xfce4-panel
"$HOME/xfce-aurora/patched-panel/bin/xfce4-panel" --disable-wm-check
```

Rollback: kill the patched panel and start `/usr/bin/xfce4-panel`.

## Upstream

XFCE develops on GitLab: <https://gitlab.xfce.org/panel-plugins/xfce4-panel>.
The GitHub repository `xfce-mirror/xfce4-panel` is a mirror, so a pull request
there is not the upstream contribution path. For an upstream MR, split the
change into small commits (wrapper transparency, inset, shape mask) and discuss
the XEmbed tray limitation first.
