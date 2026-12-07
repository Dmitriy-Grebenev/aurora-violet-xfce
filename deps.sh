#!/usr/bin/env bash
# Best-effort dependency installer for Aurora Violet.
# Supports pacman, apt, dnf and zypper; optional plugins are installed when available.
set -euo pipefail

ASSUME_YES=0
CHECK_ONLY=0
for arg in "${@:-}"; do
    case "$arg" in
        -y|--yes) ASSUME_YES=1 ;;
        --check) CHECK_ONLY=1 ;;
        -h|--help)
            echo "usage: deps.sh [--check] [--yes]"
            exit 0
            ;;
    esac
done

H="$HOME"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ask() { [ "$ASSUME_YES" -eq 1 ] && return 0; read -r -p "$1 [y/N] " a || return 1; case "$a" in [yYдД]*) return 0 ;; *) return 1 ;; esac; }

if [ -r /etc/os-release ]; then
    # shellcheck disable=SC1091
    . /etc/os-release
else
    ID=unknown
    ID_LIKE=""
fi
ID="${ID:-unknown}"
ID_LIKE="${ID_LIKE:-}"

family=unknown
manager=""
case " $ID $ID_LIKE " in
    *arch*|*manjaro*|*endeavouros*|*garuda*|*cachyos*)
        family=arch; manager=pacman ;;
    *debian*|*ubuntu*|*linuxmint*|*lmde*|*pop*|*elementary*|*zorin*|*kali*|*neon*)
        family=debian; manager=apt ;;
    *fedora*|*rhel*|*centos*|*almalinux*|*rocky*|*nobara*)
        family=fedora; manager=dnf ;;
    *suse*|*opensuse*|*sles*)
        family=suse; manager=zypper ;;
esac

# Fallbacks for derivatives with an unusual os-release.
if [ -z "$manager" ]; then
    for m in pacman apt dnf zypper; do
        if command -v "$m" >/dev/null 2>&1; then manager="$m"; break; fi
    done
fi

case "$manager" in
    pacman) family=arch ;;
    apt) family=debian ;;
    dnf) family=fedora ;;
    zypper) family=suse ;;
esac

echo "Aurora Violet dependencies"
echo "  distro: ${PRETTY_NAME:-$ID}"
echo "  family: $family"
echo "  manager: ${manager:-unknown}"

xfce_ver=""
if command -v xfce4-panel >/dev/null 2>&1; then
    xfce_ver="$(xfce4-panel --version 2>/dev/null | awk '/xfce4-panel/{print $2; exit}')"
    echo "  xfce4-panel: ${xfce_ver:-unknown}"
    case "$xfce_ver" in
        4.20*|4.21*|4.22*|5.*) ;;
        "") ;;
        *) echo "  ! тема рассчитана на XFCE 4.20; на $xfce_ver часть настроек может не примениться" ;;
    esac
fi

case " $ID $ID_LIKE " in
    *rhel*|*centos*|*almalinux*|*rocky*)
        echo "  i для RHEL-совместимых может понадобиться EPEL: sudo dnf install epel-release" ;;
esac

# Core package names per family.
common=(zstd tar fontconfig)
case "$family" in
    arch)
        core=(xfce4-panel xfwm4 xfdesktop xfconf xfce4-terminal picom "${common[@]}"
              xfce4-whiskermenu-plugin xfce4-pulseaudio-plugin xfce4-battery-plugin)
        optional=(xfce4-docklike-plugin)
        ;;
    debian)
        core=(xfce4-panel xfwm4 xfdesktop4 xfconf xfce4-terminal picom "${common[@]}"
              xfce4-whiskermenu-plugin xfce4-pulseaudio-plugin xfce4-battery-plugin)
        optional=(xfce4-docklike-plugin)
        ;;
    fedora)
        core=(xfce4-panel xfwm4 xfdesktop xfconf xfce4-terminal picom "${common[@]}"
              xfce4-whiskermenu-plugin xfce4-pulseaudio-plugin xfce4-battery-plugin)
        optional=(xfce4-docklike-plugin)
        ;;
    suse)
        core=(xfce4-panel xfwm4 xfdesktop xfconf xfce4-terminal picom "${common[@]}"
              xfce4-whiskermenu-plugin xfce4-pulseaudio-plugin xfce4-battery-plugin)
        optional=(xfce4-docklike-plugin)
        ;;
    *)
        echo "  ! неизвестный дистрибутив; установи XFCE 4.20 и плагины вручную (README)."
        exit 1
        ;;
esac

installed() {
    case "$manager" in
        pacman) pacman -Q "$1" >/dev/null 2>&1 ;;
        apt) dpkg-query -W -f='${Status}' "$1" 2>/dev/null | grep -q "install ok installed" ;;
        dnf|zypper) rpm -q "$1" >/dev/null 2>&1 ;;
    esac
}

available() {
    case "$manager" in
        pacman) pacman -Si "$1" >/dev/null 2>&1 || pacman -Q "$1" >/dev/null 2>&1 ;;
        apt) apt-cache show "$1" >/dev/null 2>&1 ;;
        dnf) dnf -q info "$1" >/dev/null 2>&1 ;;
        zypper) zypper --non-interactive info "$1" >/dev/null 2>&1 ;;
    esac
}

missing_core=()
unavailable_core=()
for p in "${core[@]}"; do
    if ! installed "$p"; then
        if available "$p"; then
            missing_core+=("$p")
        else
            unavailable_core+=("$p")
        fi
    fi
done

missing_optional=()
unavailable_optional=()
for p in "${optional[@]}"; do
    if ! installed "$p"; then
        if available "$p"; then
            missing_optional+=("$p")
        else
            unavailable_optional+=("$p")
        fi
    fi
done

have_icons() {
    [ -d "$H/.icons/Tela-circle-purple" ] || [ -d "/usr/share/icons/Tela-circle-purple" ] || \
    [ -d "$H/.local/share/icons/Tela-circle-purple" ]
}
have_cursor() {
    [ -d "$H/.icons/Bibata-Modern-Ice" ] || [ -d "/usr/share/icons/Bibata-Modern-Ice" ] || \
    [ -d "$H/.local/share/icons/Bibata-Modern-Ice" ]
}

echo
if [ "${#missing_core[@]}" -eq 0 ] && [ "${#unavailable_core[@]}" -eq 0 ]; then
    echo "  core: OK"
else
    [ "${#missing_core[@]}" -gt 0 ] && echo "  core missing: ${missing_core[*]}"
    [ "${#unavailable_core[@]}" -gt 0 ] && echo "  core unavailable in repos: ${unavailable_core[*]}"
fi
if [ "${#missing_optional[@]}" -eq 0 ] && [ "${#unavailable_optional[@]}" -eq 0 ]; then
    echo "  docklike: OK"
elif [ "${#missing_optional[@]}" -gt 0 ]; then
    echo "  docklike missing: ${missing_optional[*]}"
else
    echo "  docklike: нет в репозитории (${unavailable_optional[*]})"
fi
have_icons && echo "  icons: OK" || echo "  icons: нет Tela-circle-purple"
have_cursor && echo "  cursor: OK" || echo "  cursor: нет Bibata-Modern-Ice"

if [ "$CHECK_ONLY" -eq 1 ]; then
    exit 0
fi

if [ "${#missing_core[@]}" -eq 0 ] && [ "${#missing_optional[@]}" -eq 0 ]; then
    echo "Все основные пакеты уже установлены."
    exit 0
fi

echo
echo "Будут установлены:"
[ "${#missing_core[@]}" -gt 0 ] && echo "  core: ${missing_core[*]}"
[ "${#missing_optional[@]}" -gt 0 ] && echo "  optional: ${missing_optional[*]}"
ask "Продолжить установку пакетов?" || exit 0

SUDO=""
if [ "$(id -u)" -ne 0 ]; then
    if command -v sudo >/dev/null 2>&1; then
        SUDO="sudo"
    else
        echo "Нужен root или sudo. Запусти от root либо установи пакеты вручную."
        exit 1
    fi
fi

install_pkgs() {
    [ "$#" -eq 0 ] && return 0
    case "$manager" in
        pacman) $SUDO pacman -S --needed --noconfirm "$@" ;;
        apt) $SUDO apt-get install -y "$@" ;;
        dnf) $SUDO dnf install -y "$@" ;;
        zypper) $SUDO zypper --non-interactive install "$@" ;;
    esac
}

if [ "${#missing_core[@]}" -gt 0 ]; then
    install_pkgs "${missing_core[@]}" || { echo "Не удалось установить core-пакеты."; exit 1; }
fi
if [ "${#missing_optional[@]}" -gt 0 ]; then
    install_pkgs "${missing_optional[@]}" || echo "  docklike не установился — будет tasklist."
fi

# docklike from AUR on Arch if it is not in the official repositories.
if [ "$family" = arch ] && ! installed xfce4-docklike-plugin; then
    AUR_HELPER="$(command -v yay || command -v paru || true)"
    if [ -n "$AUR_HELPER" ]; then
        if ask "Поставить xfce4-docklike-plugin из AUR через ${AUR_HELPER##*/}?"; then
            "$AUR_HELPER" -S --needed --noconfirm xfce4-docklike-plugin || true
        fi
    else
        echo "  docklike: нет в репозитории и нет yay/paru — поставь вручную."
    fi
fi

# Tela/Bibata: AUR is the only automated path, otherwise point to the projects.
if ! have_icons || ! have_cursor; then
    echo
    echo "Иконки/курсор не найдены:"
    echo "  Tela:   https://github.com/vinceliuice/Tela-icon-theme"
    echo "  Bibata: https://github.com/ful1e5/Bibata_Cursor"
    if [ "$family" = arch ]; then
        AUR_HELPER="$(command -v yay || command -v paru || true)"
        if [ -n "$AUR_HELPER" ] && ask "Поставить Tela/Bibata из AUR через ${AUR_HELPER##*/}?"; then
            "$AUR_HELPER" -S --needed --noconfirm tela-circle-icon-theme bibata-cursor-theme || true
        fi
    else
        echo "  На этом дистрибутиве поставь их вручную в ~/.icons или /usr/share/icons."
    fi
fi

echo "Готово."
