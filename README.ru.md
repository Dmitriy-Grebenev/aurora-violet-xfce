# Aurora Violet XFCE

[English](README.md) · **Русский**

Тёмно-фиолетовый верхний бар для XFCE 4.20: на всю ширину, с автоскрытием, бирюзовой линией и выразительной типографикой. Плюс режимы **Work / Wow** и опциональный экран входа LightDM.

Это не просто набор скриншотов, а **тема-пакет**: GTK-тема, xfwm4, шрифты, обои, панель, терминал и установщик с откатом.

![Панель](docs/panel.png)

## Быстрая установка

```bash
git clone https://github.com/Dmitriy-Grebenev/aurora-violet-xfce.git
cd aurora-violet-xfce
bash install.sh          # спросит про зависимости
# или
bash install.sh --yes    # без вопросов, зависимости через pacman/yay
```

`install.sh`:

1. проверяет XFCE и зависимости, при `--yes` сам ставит недостающие пакеты через `deps.sh` (`pacman`/`apt`/`dnf`/`zypper`);
2. делает бэкап текущих настроек в `~/.local/state/aurora-violet/`;
3. распаковывает тему `Orchis-Aurora`, шрифты и обои;
4. применяет панель, часы, терминал, обои и `aurora-mode`;
5. перезапускает панель и рабочий стол.

Откат:

```bash
bash uninstall.sh
```

## Зависимости

Обязательное:

- XFCE 4.20 / GTK 3;
- `xfce4-panel`, `xfwm4`, `xfdesktop`, `xfconf`, `xfce4-terminal`;
- `tar` и `zstd` — для распаковки assets;
- `picom` — для режима Wow;
- `xfce4-docklike-plugin`, `xfce4-whiskermenu-plugin`, `xfce4-pulseaudio-plugin`, `xfce4-battery-plugin`.

Иконки и курсор **не входят** в репозиторий — они большие и распространяются отдельно:

```bash
# Arch / Manjaro, имена пакетов могут отличаться
yay -S tela-circle-icon-theme bibata-cursor-theme
```

Либо положи вручную:

```text
~/.icons/Tela-circle-purple
~/.icons/Bibata-Modern-Ice
```

Без них установка тоже работает — XFCE возьмёт fallback-тему, но вид будет не тот. `install.sh --yes` попробует поставить их, где возможно (AUR на Arch).

Репозиторий занимает около 2–3 МБ: тема и шрифты лежат в сжатых `assets/*.tar.zst`, иконки и курсор — отдельные зависимости.

### Поддерживаемые дистрибутивы

`deps.sh` определяет пакетный менеджер и ставит основные пакеты XFCE на:

- **Arch / Manjaro / EndeavourOS / Garuda / CachyOS** — `pacman`; docklike/иконки через AUR (`yay`/`paru`);
- **Debian / Ubuntu / Linux Mint / Pop!_OS / Zorin / Kali** — `apt`;
- **Fedora / Nobara / RHEL / Rocky / AlmaLinux** — `dnf`; для RHEL-семейства может понадобиться EPEL;
- **openSUSE Leap / Tumbleweed / SLES** — `zypper`.

```bash
bash deps.sh --check   # показать, чего не хватает
bash deps.sh --yes     # поставить доступные пакеты
```

`install.sh` вызывает `deps.sh` автоматически; `--no-deps` — пропустить. Опциональные компоненты, которых нет в официальных репозиториях (часто `xfce4-docklike-plugin`, Tela, Bibata), не ставятся молча — скрипт покажет ссылки. Без docklike `apply-user.sh` откатится на обычный tasklist. Tela/Bibata можно положить в `~/.icons` или `/usr/share/icons` — XFCE найдёт тему по имени.

Другие дистрибутивы: поставь зависимости XFCE вручную; `install.sh` всё равно распакует тему/шрифты и применит настройки. Скрипт greeter рассчитан только на **LightDM GTK greeter**; GDM/SDDM не поддерживаются.

## Что внутри

- `deps.sh` — детект зависимостей для Arch, Debian/Ubuntu, Fedora/RHEL, openSUSE;
- панель на всю ширину, тёмно-фиолетовая `#0D0620`, без градиента;
- автоскрытие: уезжает и выезжает при наведении на верхний край;
- бирюзовая линия снизу проходит под всеми плагинами;
- шрифты: **Tektur** (UI), **Unbounded** (заголовки), **Rubik Glitch** (время), **Cascadia Code** (моно/терминал), **Onest** (запасной) — упакованы в `assets/fonts.tar.zst`;
- тема **Orchis-Aurora** (GTK3/4 + xfwm4) — включена в `assets/theme.tar.zst`;
- обои `violet-aurora.jpg`;
- режимы **Work / Wow** по `Super+Shift+W`;
- LightDM greeter — опционально;
- экспериментальные патчи `xfce4-panel` и battery — отдельно, не применяются по умолчанию.

## Перенос на другое устройство

Собери переносимый архив (тема и шрифты уже внутри как сжатые assets):

```bash
bash pack.sh
# dist/aurora-violet-theme-YYYYMMDD.tar.gz (~2 МБ)
```

На другом устройстве:

```bash
tar -xzf aurora-violet-theme-*.tar.gz
cd aurora-violet-theme-*
bash install.sh
```

Установщик сам подстраивает позицию панели под ширину экрана через `xrandr` (fallback — 1920). Иконки/курсор нужно поставить отдельно, как описано выше.

## Ручная установка

Если не нужен бэкап/установщик:

```bash
# тема должна лежать в ~/.themes/Orchis-Aurora
bash apply-user.sh
```

`apply-user.sh` ставит шрифты в `~/.local/share/fonts/aurora`, копирует `gtk-3.0.css`/`gtk-4.0.css`, настраивает панель, docklike, часы, терминал, обои и `aurora-mode`.

## Панель

```bash
# ширина: 100 = на всю ширину
xfconf-query -c xfce4-panel -p /panels/panel-0/length -s 100

# цвет #0D0620 = 13,6,32
xfconf-query -c xfce4-panel -p /panels/panel-0/background-rgba \
  -t double -s 0.051 -t double -s 0.024 -t double -s 0.125 -t double -s 1.0

# автоскрытие: 2 = всегда
xfconf-query -c xfce4-panel -p /panels/panel-0/autohide-behavior -s 2
```

Бирюзовая линия:

```css
#XfcePanelWindow {
    border-bottom: 1px solid rgba(94, 234, 212, 0.28);
}
#XfcePanelWindowWrapper {
    border-bottom: 1px solid rgba(94, 234, 212, 0.28);
}
```

Вторая часть нужна потому, что внешние плагины XFCE 4.20 живут в отдельных wrapper-окнах и иначе перекрывают линию.

## Work / Wow

```bash
aurora-mode work     # xfwm compositor, без blur
aurora-mode wow      # picom: blur, скругления, тени
aurora-mode toggle   # переключение
```

Горячая клавиша `Super+Shift+W` настраивается в `apply-user.sh`. Конфиг picom — `picom.conf`.

## Greeter (опционально)

```bash
pkexec bash update-greeter.sh
```

Скрипт ставит Tektur, копирует тему и обои в системные каталоги, правит `/etc/lightdm/lightdm-gtk-greeter.conf`. Сначала сделай бэкап конфига greeter.

## Патчи (экспериментально)

В `patches/`:

- `xfce4-panel-4.20.8-aurora.patch` — прозрачные wrapper-окна, inset для внешних плагинов, скруглённая shape-маска панели;
- `xfce4-battery-plugin-1.2.0-inset.patch` — отступы для батареи.

Они **не применяются** установкой выше. Это исследовательская ветка: полностью убрать фон у XEmbed-иконок трея и обеспечить идеальную линию пока не удалось. Инструкции — в `patches/README.md`.

## Скриншоты

- `docs/panel.png` — итоговая панель.

## Лицензии

- скрипты и конфиги — MIT, см. `LICENSE`;
- тема `Orchis-Aurora` — GPL, `COPYING` внутри `assets/theme.tar.zst`;
- шрифты — SIL OFL 1.1, лицензии внутри `assets/fonts.tar.zst`;
- иконки Tela и курсор Bibata устанавливаются отдельно, по лицензиям их авторов;
- обои — проверь условия исходного изображения перед публичным распространением.

## Благодарности

Evil Martians (Tektur, Unbounded, Rubik Glitch), Onest, Cascadia Code, Orchis theme, Tela Circle, Bibata, XFCE.
