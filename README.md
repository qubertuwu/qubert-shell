<div align="center">
  <img src="assets/banner.svg" width="100%" alt="Qubert Shell">
</div>

<div align="center">

**Полностью кастомная оболочка для Hyprland: Quickshell-шелл на Material 3 Expressive + Hyprland-конфиг на Lua + куча личных фишек.**

[![CachyOS](https://img.shields.io/badge/CachyOS-08A283?style=for-the-badge&logo=cachyos&logoColor=white&labelColor=0d0b1a)](https://cachyos.org)
[![Arch Linux](https://img.shields.io/badge/Arch_Linux-1793D1?style=for-the-badge&logo=archlinux&logoColor=white&labelColor=0d0b1a)](https://archlinux.org)
[![Hyprland](https://img.shields.io/badge/Hyprland_0.57%2B-58E1FF?style=for-the-badge&logo=hyprland&logoColor=11111b&labelColor=0d0b1a)](https://hypr.land)
[![Quickshell](https://img.shields.io/badge/Quickshell-QML-8B7BFF?style=for-the-badge&logo=qt&logoColor=white&labelColor=0d0b1a)](https://quickshell.org)
[![License](https://img.shields.io/badge/License-GPL--3.0-2ea043?style=for-the-badge&labelColor=0d0b1a)](#-лицензия)

[Скриншоты](#-скриншоты) · [Фишки](#-фишки) · [Горячие клавиши](#%EF%B8%8F-горячие-клавиши) · [Структура](#-структура-репозитория) · [Установка](#-установка)

</div>

---

## ✨ Что это

Это мой личный рабочий стол целиком: **Hyprland + Quickshell**. Не просто набор обоев и конфигов, а полностью собранная среда — от композитора и горячих клавиш до виджетов на рабочем столе, переводчика с экрана и селектора обоев.

За основу UI взят **[end4-pC](https://github.com/pctrade/end4-pC)** — мой форк **[illogical-impulse](https://github.com/end-4/dots-hyprland)** от [@end-4](https://github.com/end-4). Конфиг Hyprland написан на **Lua** в стиле [Caelestia](https://github.com/caelestia-dots). Всё вместе доработано под себя: русская локализация, переводчик, OCR-перевод по выделению, интеграция Wallpaper Engine, видео-обои через `mpvpaper`, погодный виджет и много мелочей.

> Скриншоты сделаны на живой системе: CachyOS, Hyprland 0.57.2, Quickshell (noctalia-qs 0.0.12), NVIDIA RTX 4060, 2560×1440 @ 165 Гц.

---

## 📸 Скриншоты

| 🖥️ Рабочий стол | 🚀 Лаунчер / поиск | ⚙️ Быстрые настройки |
|:---:|:---:|:---:|
| ![Desktop](screenshots/01-desktop.jpg) | ![Launcher](screenshots/02-launcher.jpg) | ![Quick settings](screenshots/03-quick-settings.jpg) |

| 🎛️ Настройки оболочки | 🌐 Переводчик | 🎵 Медиа-панель |
|:---:|:---:|:---:|
| ![Settings](screenshots/04-settings.jpg) | ![Translator](screenshots/05-translator.jpg) | ![Media](screenshots/06-media-player.jpg) |

| 🖼️ Обои и темы | 🔐 Меню сессии | 🕐 Часы и календарь |
|:---:|:---:|:---:|
| ![Wallpapers](screenshots/07-wallpapers.jpg) | ![Session](screenshots/08-session.jpg) | ![Clock](screenshots/09-clock.jpg) |

---

## 🧩 Фишки

### 🪟 Оболочка (Quickshell / end4-pC)
- **Панель снизу** с воркспейсами, погодой, часами, медиа, системными иконками, треем, скоростью сети и кнопкой питания. Раскладку можно менять в настройках (drag-free: кнопки `+`/`×` по зонам).
- **Виджеты рабочего стола**: пиксельные часы, календарь, погода, ресурсы (CPU/RAM/DISK), заметки, To-Do, Pomodoro/секундомер/таймер, медиаплеер, визуализатор, карточка пользователя, мировое время, картинки.
- **Лаунчер**: поиск приложений, калькулятор, математика, веб-поиск, выполнение команд, режимы буфера обмена и эмодзи, обзор воркспейсов и просмотр всех горячих клавиш (ввести `<`).
- **Overview** с превью окон и сеткой воркспейсов.
- **Две боковые панели**: слева — медиа и AI-чат, справа — быстрые настройки, громкость/яркость, уведомления, Pomodoro и секундомер.
- **Настройки** — отдельное приложение на Quickshell: раскладка панели, обои и цвета, интерфейс, быстрые действия, рабочий стол и т.д.
- **Экран блокировки** с генерацией палитры из обоев и PAM-авторизацией.
- **Меню сессии**: блокировка, сон, выход, смена пользователя, suspend, выключение, перезагрузка, гибернация.
- **OSD** для громкости/яркости, экранная клавиатура, уведомления с историей и группировкой, буфер обмена (`cliphist`), эмодзи-пикер.
- **Dock**, вертикальная панель, меню рабочего стола, drop-overlay, скругления экрана, anti-flashbang шейдер.

### 🎨 Оформление
- **Material 3 Expressive**: палитра генерируется из обоев (`matugen`), автоматическая тема для Qt/GTK/терминала.
- **Обои**: обычные, тематические, **Wallpaper Engine**, видео-обои через `mpvpaper`, случайный выбор, поиск по каталогу.
- **Шрифты**: Google Sans Flex, Space Grotesk, Readex Pro, JetBrains Mono NF, Material Symbols Rounded.
- Светлая/тёмная тема, прозрачность, настраиваемые скругления, анимации в стиле Material.

### 🌐 Переводчик и OCR
- **Переводчик** (`Super + T`): Google Translate, EN↔RU, режим кода, вставка/выделение, перевод выделенного текста.
- **OCR-перевод по области** (`Super + Shift + T`): выделяешь область на экране → `tesseract` (eng+rus) распознаёт текст → перевод. Работает как Google Lens.
- **Экранный переводчик** с оверлеем поверх окон.

### 🖥️ Система и Hyprland
- Конфиг Hyprland на **Lua**: анимации, правила окон, группы, жесты, special-workspace'ы.
- **Группы окон** (табы), PiP, плавающие окна, «нормализация» размера, центрирование.
- **Жесты**: 4 пальца влево/вправо — воркспейсы, 3 пальца вверх/вниз — special workspace, 4 пальца вниз — suspend-then-hibernate.
- **Горячие клавиши** с поддержкой русской раскладки (дублируются на `Cyrillic_*`).
- **Запись экрана** через `caelestia record` / `gpu-screen-recorder`, скриншоты `grim` + `swappy`, пипетка `hyprpicker`.
- **Игровые правила**: tearing, fullscreen, отключение blur/shadow, `MangoHud`.
- **NVIDIA**: авто-детект драйвера, `LIBVA_DRIVER_NAME=nvidia`, `no_hardware_cursors`.

---

## ⌨️ Горячие клавиши

Полная таблица — в **[docs/HOTKEYS.md](docs/HOTKEYS.md)**. Самое важное:

| Действие | Клавиши |
|---|---|
| Лаунчер | `Super + D` |
| Настройки | `Super + I` / `Super + Esc` |
| Терминал / браузер / файлы | `Super + Q` / `Super + F` / `Super + E` |
| Боковая панель | `Super + N` |
| Меню сессии | `Ctrl + Alt + Delete` |
| Блокировка | `Super + L` |
| Селектор обоев | `Super + W` |
| Переводчик | `Super + T` |
| OCR-перевод области | `Super + Shift + T` |
| Скриншот области | `Super + Shift + S` |
| Запись экрана | `Ctrl + Alt + R` |
| Буфер обмена / эмодзи | `Super + V` / `Super + .` |
| Воркспейсы 1–10 | `Super + 1…0` |
| Переместить окно на воркспейс | `Super + Shift + 1…0` |
| Спец-воркспейс | `Super + S` |
| Фуллскрин | `Super + F11` |
| Закрыть окно | `Super + C` |

> В лаунчере введи `<` — он покажет все забинженные клавиши прямо из конфига.

---

## 📁 Структура репозитория

```
qubert-shell/
├── config/
│   ├── hypr/                     # Hyprland: Lua-конфиг, переменные, правила, анимации
│   │   ├── hyprland.lua
│   │   ├── variables.lua
│   │   ├── hyprland/
│   │   │   ├── keybinds.lua      # все горячие клавиши
│   │   │   ├── animations.lua
│   │   │   ├── rules.lua
│   │   │   ├── gestures.lua
│   │   │   └── ...
│   │   ├── scheme/               # текущая палитра
│   │   └── utils/
│   ├── caelestia/                # hypr-user.lua (NVIDIA, мониторы, автозапуск)
│   ├── quickshell/end4-pC/       # сам шелл (QML)
│   └── illogical-impulse/        # настройки шелла (раскладка панели, виджеты, тема)
├── assets/banner.svg            # баннер для README
├── screenshots/                  # скриншоты для README
├── docs/
│   ├── HOTKEYS.md                # полный список горячих клавиш
│   ├── FEATURES.md               # подробно про фишки
│   └── SYSTEM.md                 # железо, версии, зависимости, архитектура
├── install.sh
├── LICENSE
└── README.md
```

---

## 🚀 Установка

> [!WARNING]
> Это персональный rice. Он заточен под мой монитор (2560×1440), NVIDIA и CachyOS. Перед установкой сделай бэкап `~/.config` — `install.sh` умеет сохранять старые конфиги в `~/.config-backup-*`.

### 1. Зависимости (Arch / CachyOS)

```bash
sudo pacman -S --needed \
  hyprland noctalia-qs qt6-base qt6-declarative qt6-wayland qt6-svg qt6-5compat \
  pipewire wireplumber networkmanager bluez bluez-utils \
  brightnessctl playerctl grim slurp swappy hyprpicker wl-clipboard cliphist \
  ydotool wtype matugen cava gpu-screen-recorder mpvpaper hyprsunset \
  fish starship foot fuzzel dolphin kate firefox
```

Дополнительно могут понадобиться: `tesseract` + `tesseract-data-eng` + `tesseract-data-rus` (OCR), `swww`/`hyprpaper` (статические обои), `songrec` (распознавание музыки), `easyeffects` (эквалайзер), `mission-center` (монитор задач).

### 2. Клонирование и установка

```bash
git clone https://github.com/qubertuwu/qubert-shell.git ~/qubert-shell
cd ~/qubert-shell
./install.sh
```

Скрипт скопирует:

| Из репозитория | Куда |
|---|---|
| `config/hypr/` | `~/.config/hypr/` |
| `config/caelestia/` | `~/.config/caelestia/` |
| `config/quickshell/end4-pC/` | `~/.config/quickshell/end4-pC/` |
| `config/illogical-impulse/config.json` | `~/.config/illogical-impulse/config.json` |

### 3. Подгони под себя

- `config/hypr/hypr-user.lua` — мониторы, NVIDIA, автозапуск `mpvpaper` (путь к видео-обоям).
- `config/hypr/variables.lua` — приложения по умолчанию, отступы, анимации, бинды.
- `config/illogical-impulse/config.json` — раскладка панели, виджеты, тема (можно удалить, чтобы начать с дефолта).

### 4. Запуск

```bash
hyprctl reload
# или перелогинься в Hyprland
qs -c end4-pC -d     # если шелл не поднялся сам
```

> Шелл автоматически стартует из `config/hypr/hyprland/execs.lua` при старте Hyprland.

---

## ⚠️ Примечания

- Конфиг Hyprland — **Lua**, нужен Hyprland с поддержкой Lua-конфигурации (в CachyOS это `hyprland 0.57.2-2.1`; в других дистрибутивах проверь наличие `lua` в зависимостях).
- В репозитории исправлены глобалы `caelestia:*` → `quickshell:*` для яркости и MPRIS-медиа, чтобы клавиши работали именно с end4-pC.
- Видео-обои (`The Last of Us`) **не входят** в репозиторий — это копирайтный материал. Замени путь в `hypr-user.lua` на своё видео.
- `noctalia-qs` может ругаться на несовпадение версии Qt (собран под 6.11, система 6.12) — на работу не влияет, но пакет лучше пересобрать.
- Шелл использует `~/.config/illogical-impulse/config.json` как хранилище настроек (общее имя с end-4), это нормально.

---

## 🙏 Благодарности

- **[@end-4](https://github.com/end-4)** — за [dots-hyprland](https://github.com/end-4/dots-hyprland) / illogical-impulse. Основа всего UI.
- **[@pctrade](https://github.com/pctrade)** — за форк [end4-pC](https://github.com/pctrade/end4-pC), из которого вырос этот rice.
- **[Caelestia](https://github.com/caelestia-dots)** — за Lua-конфиг Hyprland, CLI и вдохновение.
- **[Quickshell](https://quickshell.org/)** — за сам фреймворк.
- **[gh0stzk](https://github.com/gh0stzk)** — за погодный API.
- Всем, кто делал шейдеры, иконки и вдохновлял.

---

## 📄 Лицензия

**GPL-3.0** — см. [LICENSE](LICENSE). Это производная работа от end4-pC / illogical-impulse, поэтому лицензия сохраняется.

<div align="center">

**[GitHub](https://github.com/qubertuwu/qubert-shell)** · **[Issues](https://github.com/qubertuwu/qubert-shell/issues)** · **[Лицензия](LICENSE)**

Сделано с ❤️ на CachyOS · Hyprland · Quickshell

<sub>GPL-3.0 · qubertuwu</sub>

</div>
