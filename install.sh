#!/usr/bin/env bash
# Aurora Violet theme pack installer
# Copies the theme, fonts, wallpaper and applies all XFCE settings.
set -euo pipefail

ASSUME_YES=0
case "${1:-}" in -y|--yes) ASSUME_YES=1 ;; esac
ask() { [ "$ASSUME_YES" -eq 1 ] && return 0; read -r -p "$1 [y/N] " a || return 1; case "$a" in [yYдД]*) return 0 ;; *) return 1 ;; esac; }

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
H="$HOME"
STATE="${XDG_STATE_HOME:-$H/.local/state}/aurora-violet"
BACKUP="$STATE/backup-$(date +%Y%m%d-%H%M%S)"

echo "→ Aurora Violet: проверка окружения"

missing_cmds=0
for cmd in xfce4-panel xfconf-query xfwm4 xfdesktop fc-cache tar zstd; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "  ! не найдено: $cmd"
        missing_cmds=1
    fi
done
if [ "$missing_cmds" -ne 0 ]; then
    echo "Установи XFCE 4.20 и повтори. Прерываю."
    exit 1
fi

if ! command -v pacman >/dev/null 2>&1; then
    echo "  i автоустановка пакетов поддерживается только для Arch/Manjaro;"
    echo "    на других дистрибутивах поставь зависимости вручную (см. README)."
fi

# Optional packages / assets. They are dependencies, not bundled.
if command -v pacman >/dev/null 2>&1; then
    pkgs=()
    for pkg in xfce4-docklike-plugin xfce4-whiskermenu-plugin xfce4-pulseaudio-plugin xfce4-battery-plugin; do
        pacman -Q "$pkg" >/dev/null 2>&1 || pkgs+=("$pkg")
    done
    if [ "${#pkgs[@]}" -gt 0 ]; then
        echo "  ! не хватает пакетов: ${pkgs[*]}"
        if ask "Установить их через pacman?"; then
            sudo pacman -S --needed --noconfirm "${pkgs[@]}" || true
        fi
    fi
fi

need_icons=0
[ -d "$H/.icons/Tela-circle-purple" ] || { echo "  ! нет иконок ~/.icons/Tela-circle-purple"; need_icons=1; }
[ -d "$H/.icons/Bibata-Modern-Ice" ] || { echo "  ! нет курсора ~/.icons/Bibata-Modern-Ice"; need_icons=1; }
if [ "$need_icons" -ne 0 ]; then
    if command -v yay >/dev/null 2>&1 || command -v paru >/dev/null 2>&1; then
        AUR_HELPER="$(command -v yay || command -v paru)"
        if ask "Поставить Tela/Bibata из AUR через ${AUR_HELPER##*/}?"; then
            "$AUR_HELPER" -S --needed --noconfirm tela-circle-icon-theme bibata-cursor-theme || true
        fi
    else
        echo "  Поставь Tela-circle-purple и Bibata-Modern-Ice в ~/.icons вручную или через AUR-хелпер."
    fi
fi

missing_assets=0
[ -d "$H/.icons/Tela-circle-purple" ] || missing_assets=1
[ -d "$H/.icons/Bibata-Modern-Ice" ] || missing_assets=1
if [ "$missing_assets" -ne 0 ]; then
    echo "Можно продолжить без иконок/курсора — XFCE возьмёт fallback."
    ask "Продолжить?" || exit 1
fi

echo "→ бэкап текущих настроек: $BACKUP"
mkdir -p "$BACKUP"
backup_path() {
    local src="$1"
    [ -e "$src" ] || return 0
    local rel="${src#"$H"/}"
    mkdir -p "$BACKUP/$(dirname "$rel")"
    cp -a "$src" "$BACKUP/$rel"
}
for p in \
    "$H/.themes/Orchis-Aurora" \
    "$H/.config/xfce4" \
    "$H/.config/gtk-3.0" \
    "$H/.config/gtk-4.0" \
    "$H/.config/aurora" \
    "$H/.local/share/fonts/aurora" \
    "$H/.local/bin/aurora-mode" \
    "$H/.config/autostart/aurora-mode.desktop"
do
    backup_path "$p"
done
mkdir -p "$STATE"
printf '%s\n' "$BACKUP" > "$STATE/last-backup"

echo "→ тема и шрифты (из assets)"
[ -f "$ROOT/assets/theme.tar.zst" ] || { echo "Нет assets/theme.tar.zst"; exit 1; }
[ -f "$ROOT/assets/fonts.tar.zst" ] || { echo "Нет assets/fonts.tar.zst"; exit 1; }

mkdir -p "$H/.themes" "$ROOT/fonts"
rm -rf "$H/.themes/Orchis-Aurora"
tar --zstd -xf "$ROOT/assets/theme.tar.zst" -C "$H/.themes"
tar --zstd -xf "$ROOT/assets/fonts.tar.zst" -C "$ROOT/fonts"

echo "→ шрифты, обои, панель, терминал"
bash "$ROOT/apply-user.sh"

echo "→ перезапуск панели и рабочего стола"
xfce4-panel -r >/dev/null 2>&1 || true
sleep 1
xfdesktop --reload >/dev/null 2>&1 || true

cat <<EOF

Готово. Тема установлена.
Бэкап: $BACKUP
Откат:  bash "$ROOT/uninstall.sh"

Если иконки/курсор не поставились, проверь:
  ~/.icons/Tela-circle-purple
  ~/.icons/Bibata-Modern-Ice
EOF
