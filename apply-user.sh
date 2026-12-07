#!/usr/bin/env bash
# ============================================================
#  Aurora Glass — применение пользовательской части
# ============================================================
set -euo pipefail

H="$HOME"
A="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
mkdir -p "$H/.config/aurora"
printf '%s\n' "$A" > "$H/.config/aurora/path"
setp() { xfconf-query -c "$1" -p "$2" -n -t "$3" -s "$4" 2>/dev/null || xfconf-query -c "$1" -p "$2" -s "$4"; }
setarr() { local ch="$1" p="$2"; shift 2; xfconf-query -c "$ch" -p "$p" -n "$@" >/dev/null 2>&1 || xfconf-query -c "$ch" -p "$p" "$@" >/dev/null 2>&1 || true; }

echo "→ fonts"
mkdir -p "$H/.local/share/fonts/aurora"
for f in Tektur.ttf Unbounded.ttf RubikGlitch.ttf CascadiaCode.ttf; do
    if [ -f "$A/fonts/$f" ]; then
        install -m 644 "$A/fonts/$f" "$H/.local/share/fonts/aurora/$f"
    fi
done
fc-cache -f >/dev/null 2>&1 || true

echo "→ aurora-mode"
install -d "$H/.local/bin"
install -m 755 "$A/bin/aurora-mode" "$H/.local/bin/aurora-mode"

echo "→ GTK CSS"
install -m 644 "$A/gtk-3.0.css" "$H/.config/gtk-3.0/gtk.css"
install -m 644 "$A/gtk-4.0.css" "$H/.config/gtk-4.0/gtk.css"

echo "→ xsettings"
setp xsettings /Net/ThemeName            string "Orchis-Aurora"
setp xsettings /Net/IconThemeName        string "Tela-circle-purple"
setp xsettings /Gtk/CursorThemeName      string "Bibata-Modern-Ice"
setp xsettings /Gtk/CursorThemeSize      int    22
setp xsettings /Gtk/FontName             string "Tektur Medium 10.5"
setp xsettings /Gtk/MonospaceFontName    string "Cascadia Code 10.5"
setp xsettings /Gtk/ToolbarStyle         string "icons"
setp xsettings /Xft/DPI                  int    96
setp xsettings /Xft/Antialias            int    1
setp xsettings /Xft/RGBA                 string "rgb"

echo "→ xfwm4"
setp xfwm4 /general/theme                   string "Orchis-Aurora"
setp xfwm4 /general/title_font              string "Unbounded SemiBold 9.5"
setp xfwm4 /general/title_alignment         double 0.5
setp xfwm4 /general/button_layout           string "O|HMC"
setp xfwm4 /general/full_width_title        bool   true
setp xfwm4 /general/use_compositing         bool   true
setp xfwm4 /general/shadow_opacity          int    55
setp xfwm4 /general/show_frame_shadow       bool   true
setp xfwm4 /general/show_dock_shadow        bool   false
setp xfwm4 /general/snap_to_windows         bool   true
setp xfwm4 /general/double_click_action     string "maximize"
setp xfwm4 /general/titleless_maximize      bool   false

echo "→ panel geometry"
setp xfce4-panel /panels/panel-0/size             int    46
setp xfce4-panel /panels/panel-0/length           double 100
setp xfce4-panel /panels/panel-0/length-adjust    bool   false
SCREEN_W="$(xrandr --current 2>/dev/null | awk '/ current /{print $8; exit}' | cut -dx -f1)"
[ -n "${SCREEN_W:-}" ] || SCREEN_W=1920
setp xfce4-panel /panels/panel-0/position         string "p=9;x=$((SCREEN_W / 2));y=0"
setp xfce4-panel /panels/panel-0/autohide-behavior int   2
setp xfce4-panel /panels/panel-0/popdown-speed    int   10
setp xfce4-panel /panels/panel-0/position-locked  bool   true
setp xfce4-panel /panels/panel-0/mode             int    0
setp xfce4-panel /panels/panel-0/background-style int    1
setarr xfce4-panel /panels/panel-0/background-rgba \
    -t double -s 0.051 -t double -s 0.024 -t double -s 0.125 -t double -s 1.0
setp xfce4-panel /panels/panel-0/icon-size int 32

echo "→ whisker menu"
setp xfce4-panel /plugins/plugin-8/button-icon string "$A/wallpapers/aurora-orb-64.png"
setp xfce4-panel /plugins/plugin-8/menu-width  int 430
setp xfce4-panel /plugins/plugin-8/menu-height int 570
setarr xfce4-panel /plugins/plugin-8/favorites \
    -t string -s "xfce4-terminal-emulator.desktop" \
    -t string -s "xfce4-file-manager.desktop" \
    -t string -s "firefox.desktop" \
    -t string -s "org.kde.falkon.desktop" \
    -t string -s "ai.opencode.desktop" \
    -t string -s "xfce4-settings-manager.desktop"

echo "→ clock"
setp xfce4-panel /plugins/plugin-5/mode         int 2
setp xfce4-panel /plugins/plugin-5/digital-layout int 1
setp xfce4-panel /plugins/plugin-5/digital-format string "%H:%M"
setp xfce4-panel /plugins/plugin-5/digital-time-format string "%H:%M"
setp xfce4-panel /plugins/plugin-5/digital-date-format string "%a, %d %b"
setp xfce4-panel /plugins/plugin-5/digital-time-font string "Rubik Glitch 17"
setp xfce4-panel /plugins/plugin-5/digital-date-font string "Tektur Medium 10"
setp xfce4-panel /plugins/plugin-5/tooltip-format string "%A, %d %B %Y"

echo "→ docklike"
if [ -f /usr/share/xfce4/panel/plugins/docklike.desktop ] \
   || [ -f /usr/local/share/xfce4/panel/plugins/docklike.desktop ] \
   || [ -f "$H/.local/share/xfce4/panel/plugins/docklike.desktop" ]; then
    setp xfce4-panel /plugins/plugin-10 string "docklike"
    # docklike хранит закреплённые приложения в своём rc-файле, не в xfconf
    mkdir -p "$H/.config/xfce4/panel"
    cat > "$H/.config/xfce4/panel/docklike-10.rc" <<'EOF'
[user]
pinned=firefox;org.telegram.desktop;xfce4-terminal;thunar;ai.opencode;org.kde.falkon;
iconSize=30
indicatorStyle=0
showPreviews=true
showWindowCount=false
EOF
    # второй разделитель, чтобы часы стояли по центру
    setp xfce4-panel /plugins/plugin-11 string "separator"
    setp xfce4-panel /plugins/plugin-11/expand bool true
    setp xfce4-panel /plugins/plugin-11/style  int 0
    # невидимые отступы по краям капсулы
    setp xfce4-panel /plugins/plugin-12 string "separator"
    setp xfce4-panel /plugins/plugin-12/expand bool false
    setp xfce4-panel /plugins/plugin-12/style  int 0
    setp xfce4-panel /plugins/plugin-13 string "separator"
    setp xfce4-panel /plugins/plugin-13/expand bool false
    setp xfce4-panel /plugins/plugin-13/style  int 0
    setarr xfce4-panel /panels/panel-0/plugin-ids \
        -t int -s 12 -t int -s 8 -t int -s 10 -t int -s 7 -t int -s 5 -t int -s 11 -t int -s 9 -t int -s 6 -t int -s 4 -t int -s 2 -t int -s 13
else
    echo "  docklike не установлен — оставляю tasklist"
    setarr xfce4-panel /panels/panel-0/plugin-ids \
        -t int -s 12 -t int -s 8 -t int -s 3 -t int -s 7 -t int -s 5 -t int -s 11 -t int -s 9 -t int -s 6 -t int -s 4 -t int -s 2 -t int -s 13
fi

echo "→ terminal"
setp xfce4-terminal /font-use-system     bool   false
setp xfce4-terminal /font-name           string "Cascadia Code 10.5"
setp xfce4-terminal /color-use-theme     bool   false
setp xfce4-terminal /color-background    string "#0A0420"
setp xfce4-terminal /color-foreground    string "#F0EAFF"
setp xfce4-terminal /color-cursor        string "#2DD4BF"
setp xfce4-terminal /color-bold          string "#F0EAFF"
setp xfce4-terminal /background-mode     string "TERMINAL_BACKGROUND_TRANSPARENT"
setp xfce4-terminal /background-darkness double 0.86
setarr xfce4-terminal /color-palette \
    -t string -s "#0A0420" -t string -s "#FB7185" \
    -t string -s "#2DD4BF" -t string -s "#FBBF24" \
    -t string -s "#6366F1" -t string -s "#A855F7" \
    -t string -s "#22D3EE" -t string -s "#E9D5FF" \
    -t string -s "#4C3A78" -t string -s "#FDA4AF" \
    -t string -s "#5EEAD4" -t string -s "#FDE68A" \
    -t string -s "#A5B4FC" -t string -s "#D8B4FE" \
    -t string -s "#67E8F9" -t string -s "#F0EAFF"

echo "→ wallpaper"
while IFS= read -r p; do
    xfconf-query -c xfce4-desktop -p "$p" -s "$A/wallpapers/violet-aurora.jpg" || true
done < <(xfconf-query -c xfce4-desktop -l | grep -E '^/backdrop/screen0/.*/last-image$' || true)
while IFS= read -r p; do
    xfconf-query -c xfce4-desktop -p "$p" -s "$A/wallpapers/violet-aurora.jpg" || true
done < <(xfconf-query -c xfce4-desktop -l | grep -E '^/backdrop/screen0/.*/image-path$' || true)
while IFS= read -r p; do
    xfconf-query -c xfce4-desktop -p "$p" -s 5 || true
done < <(xfconf-query -c xfce4-desktop -l | grep -E '^/backdrop/screen0/.*/(image-style|workspace0/image-style)$' || true)

echo "→ shortcuts"
setp xfce4-keyboard-shortcuts "/commands/custom/<Super><Shift>w" string "$H/.local/bin/aurora-mode toggle"

echo "→ autostart"
cat > "$H/.config/autostart/aurora-mode.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Aurora Mode (Work)
Comment=Возвращает режим Work при входе
Exec=$H/.local/bin/aurora-mode work
Terminal=false
NoDisplay=true
X-GNOME-Autostart-enabled=true
EOF

echo "→ apply work mode"
"$H/.local/bin/aurora-mode" work >/dev/null 2>&1 || true

echo "→ restart panel"
xfce4-panel -r >/dev/null 2>&1 || true
sleep 1
xfdesktop --reload >/dev/null 2>&1 || true

echo "USER PART OK"
