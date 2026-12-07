#!/usr/bin/env bash
# ============================================================
#  Aurora Violet — экран входа LightDM
#  Запуск (потребуется пароль):  pkexec bash ~/xfce-aurora/update-greeter.sh
# ============================================================
set -euo pipefail

[ "$(id -u)" -eq 0 ] || { echo "Запустите через pkexec: pkexec bash $0"; exit 1; }

U="${SUDO_USER:-$USER}"
A="$(cd "$(dirname "$0")" && pwd)"
THEME="$U/.themes/Orchis-Aurora"
WALL="$A/wallpapers/violet-aurora.jpg"
FONT="$A/fonts/Tektur.ttf"
CONF=/etc/lightdm/lightdm-gtk-greeter.conf

[ -f "$FONT" ]  || { echo "Не найден шрифт: $FONT"; exit 1; }
[ -d "$THEME" ] || { echo "Не найдена тема: $THEME"; exit 1; }
[ -f "$WALL" ]  || { echo "Не найден фон: $WALL"; exit 1; }

# шрифт должен быть виден пользователю lightdm, поэтому ставим системно
install -d /usr/local/share/fonts/aurora
install -m 644 "$FONT" "/usr/local/share/fonts/aurora/Tektur.ttf"
fc-cache -f >/dev/null 2>&1 || true

# тема и фон для greeter
rm -rf /usr/share/themes/Orchis-Aurora
cp -a "$THEME" /usr/share/themes/Orchis-Aurora
install -m 644 "$WALL" /usr/share/backgrounds/violet-aurora.jpg

# бэкап конфига (один раз)
[ -f "$CONF.aurora-bak" ] || cp -a "$CONF" "$CONF.aurora-bak"

sed -i \
  -e 's|^background = .*|background = /usr/share/backgrounds/violet-aurora.jpg|' \
  -e 's|^font-name = .*|font-name = Tektur Medium 11|' \
  -e 's|^theme-name = .*|theme-name = Orchis-Aurora|' \
  "$CONF"

echo "Готово. Экран входа обновлён:"
grep -E '^background|^font-name|^theme-name' "$CONF"
