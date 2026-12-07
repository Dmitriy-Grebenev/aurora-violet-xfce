#!/usr/bin/env bash
# Restore the settings backed up by install.sh
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
H="$HOME"
STATE="${XDG_STATE_HOME:-$H/.local/state}/aurora-violet"
BACKUP="$(cat "$STATE/last-backup" 2>/dev/null || true)"

if [ -z "${BACKUP:-}" ] || [ ! -d "$BACKUP" ]; then
    echo "Не найден бэкап установки ($STATE/last-backup)."
    exit 1
fi

echo "→ откат из $BACKUP"
restore_path() {
    local rel="$1"
    local src="$BACKUP/$rel"
    local dst="$H/$rel"
    if [ -e "$src" ]; then
        rm -rf "$dst"
        mkdir -p "$(dirname "$dst")"
        cp -a "$src" "$dst"
        echo "  восстановлено: $rel"
    else
        # не было до установки — убираем то, что поставили
        rm -rf "$dst"
        echo "  удалено: $rel"
    fi
}

for rel in \
    .themes/Orchis-Aurora \
    .config/xfce4 \
    .config/gtk-3.0 \
    .config/gtk-4.0 \
    .config/aurora \
    .local/share/fonts/aurora \
    .local/bin/aurora-mode \
    .config/autostart/aurora-mode.desktop
do
    restore_path "$rel"
done

fc-cache -f >/dev/null 2>&1 || true
xfce4-panel -r >/dev/null 2>&1 || true
sleep 1
xfdesktop --reload >/dev/null 2>&1 || true

echo "Готово. Настройки восстановлены из $BACKUP."
