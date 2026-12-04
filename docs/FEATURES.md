# 🧩 Фишки и устройство оболочки

Подробный разбор того, что умеет Qubert Shell и где это лежит.

---

## 🏗️ Архитектура

```
Hyprland (Lua-конфиг)  ──►  Quickshell «end4-pC» (QML)  ──►  виджеты, панели, настройки
        │                              │
        ├─ keybinds.lua                ├─ GlobalShortcut (quickshell:*)
        ├─ rules.lua                   ├─ IpcHandler (qs ipc call …)
        ├─ animations.lua              ├─ сервисы (погода, сеть, MPRIS, …)
        └─ hypr-user.lua               └─ скрипты (цвета, OCR, Wallpaper Engine)
```

- **Композитор**: Hyprland 0.57.2 с нативным Lua-конфигом.
- **Оболочка**: Quickshell (пакет `noctalia-qs`), конфиг `end4-pC`.
- **Связка**: Hyprland вызывает `qs -c end4-pC …` и глобальные шорткаты `quickshell:*`; шелл общается с Hyprland через `HyprlandBackend.qml` и `hyprctl`.
- **Настройки**: `~/.config/illogical-impulse/config.json` (раскладка панели, виджеты, тема, шрифты).

---

## 🪟 Панель (bar)

Файлы: `modules/ii/bar/`.

- Воркспейсы с индикатором special-workspace.
- Погода (`Weather.qml`), часы, медиа-контролы, системные иконки (сеть, Bluetooth, батарея, звук), трей, скорость сети, кнопка питания.
- Раскладка настраивается в **Настройки → Bar layout**: зоны Left / Center / Right, кнопки `+` и `×`, позиция (Top/Bottom/Left/Right), стили.
- Поддерживаются **вертикальная панель** (`modules/ii/verticalBar/`) и **dock** (`modules/ii/dock/`).
- Клик по часам открывает попап с календарём, задачами и uptime.

---

## 🖼️ Виджеты рабочего стола

Файлы: `modules/ii/background/widgets/`.

| Виджет | Что делает |
|---|---|
| `clock/PixelClock.qml` | Большие пиксельные часы |
| `calendar/` | Календарь с задачами |
| `weather/` | Погода (температура, влажность, ветер) |
| `resources/` | CPU / RAM / DISK |
| `notes/` | Заметки |
| `todo/` | To-Do список |
| `timers/` | Pomodoro, секундомер, обратный отсчёт |
| `media/` | Медиаплеер |
| `visualizer/` | Визуализатор CAVA |
| `usercard/` | Карточка пользователя (аватар, uptime) |
| `worldclock/` | Мировое время |
| `images/` | Картинки на рабочем столе |

Виджеты можно включать/выключать и двигать в настройках рабочего стола. Позиции и размеры хранятся в `config.json`.

---

## 🚀 Лаунчер и Overview

Файлы: `modules/ii/overview/`, `services/LauncherSearch.qml`, `services/AppSearch.qml`.

- Поиск приложений, файлов, команд, настроек.
- Калькулятор и математические выражения.
- Веб-поиск.
- Режимы: буфер обмена (`Super + V`), эмодзи (`Super + .`), Material Symbols.
- Обзор воркспейсов с живыми превью окон.
- Ввод `<` показывает все горячие клавиши.
- Поиск по настройкам: начни вводить «wallpaper», «bar», «blur» — лаунчер предложит нужную страницу настроек.

---

## ⚙️ Настройки

Файлы: `modules/ii/settings/`.

Отдельное приложение на Quickshell (не обычное окно). Разделы:

- **Bar layout** — раскладка панели.
- **Wallpaper & Colors** — обои, палитра, тема.
- **Interface** — шрифты, прозрачность, скругления.
- **Quick** — быстрые настройки.
- **Desktop** — виджеты рабочего стола.
- **Profile** — аватар, имя, онлайн-пресеты.
- И другие страницы (уведомления, звук, сеть, блокировка).

---

## 📊 Боковые панели

- **Слева** (`sidebarLeft/`): медиаплеер, AI-чат (`AiChat.qml`), переводчик, аниме-виджет.
- **Справа** (`sidebarRight/`): быстрые переключатели (Wi-Fi, Bluetooth, DND), громкость/яркость, история уведомлений с группировкой и очисткой, Pomodoro/секундомер, календарь.

---

## 🌐 Переводчик и OCR

Файлы: `modules/ii/translator/`, `modules/ii/screenTranslator/`, `scripts/ocr_translate_region.sh`, `scripts/screen_ocr_translate.py`.

- **Переводчик** (`Super + T`): Google Translate, выбор языков (по умолчанию EN→RU), режим кода (Pascal/case), вставка из буфера, перевод выделения.
- **OCR по области** (`Super + Shift + T`): `slurp` выделяет область → `grim` делает скрин → апскейл 2× → `tesseract -l eng+rus` → перевод.
- **Экранный переводчик**: оверлей поверх окон с распознанным текстом.
- Технический глоссарий: `modules/ii/translator/TechGlossary.js`.

---

## 🎨 Оформление и обои

Файлы: `services/MaterialThemeLoader.qml`, `scripts/colors/`, `modules/ii/wallpaperSelector/`.

- **Material You / Material 3 Expressive**: палитра генерируется из обоев через `matugen` и Python-скрипты.
- Применяется к Qt, GTK, терминалу, панели и виджетам.
- **Селектор обоев** (`Super + W`): вкладки All / Theme / **Wallpaper Engine** / Themes / Random, поиск.
- **Wallpaper Engine**: `scripts/sync_wallpaper_engine.py` + `watch_wallpaper_engine.sh` синхронизируют видео/сцены.
- **Видео-обои**: `mpvpaper` (автозапуск в `hypr-user.lua`).
- **Экран блокировки** генерирует отдельную палитру из lock-обоев (`LockWallpaperColorGen.qml`).
- Светлая/тёмная тема, прозрачность, скругления, anti-flashbang шейдер.

---

## 🔔 Уведомления, OSD, буфер

- Собственный notification-сервер: попапы, история, группировка по приложениям, DND, сохранение в `~/.cache/noctalia-qs/notifications/notifications.json`.
- OSD громкости/яркости и OSD смены раскладки.
- История буфера через `cliphist`, эмодзи-пикер, вставка последнего элемента.
- Экранная клавиатура (`onScreenKeyboard/`).

---

## 🎵 Медиа

- MPRIS-контролы (`services/MprisController.qml`), попап медиаплеера (`Super + M`).
- Текст песен (`services/LyricsService.qml`, `scripts/lyrics/lyrics.py`).
- Распознавание музыки (`services/SongRec.qml`, `scripts/musicRecognition/`).
- Эквалайзер (`modules/ii/equalizer/`, EasyEffects).
- Управление через `playerctl` / `qs ipc call mpris …`.

---

## 🖥️ Системные сервисы

- Сеть: Wi-Fi, Ethernet, скорость, VPN-индикаторы (`services/Network.qml`, `services/network/`).
- Bluetooth (`BluetoothStatus.qml`).
- Батарея, яркость, обновления, система (`Battery.qml`, `Brightness.qml`, `Updates.qml`, `SystemInfo.qml`).
- Ресурсы: CPU/RAM/DISK/GPU-температура.
- `hyprsunset` — ночной режим.
- `Idle.qml` — idle-таймауты и блокировка.
- Поликит-агент, keyring.

---

## 🪟 Hyprland-фишки

Файлы: `config/hypr/hyprland/`.

- **Lua-конфиг**: `hyprland.lua` подключает `variables.lua`, `hyprland/*.lua` и `~/.config/caelestia/hypr-user.lua`.
- **Группы окон**: `Super + ,`, `Super + U`, `Super + Shift + ,`.
- **Special workspaces**: `Super + S`, «Общение» `Super + Alt + D`, «To-Do» `Super + R`.
- **Правила окон** (`rules.lua`): теги opaque/float/game, PiP, Bitwarden, GTA V, Proton-игры.
- **Анимации** (`animations.lua`): кривые Material (emphasizedDecel/Accel, standard), slidefade для special.
- **Жесты** (`gestures.lua`): 4 пальца — воркспейсы, 3 — special, 4 вниз — suspend.
- **NVIDIA**: авто-детект, `LIBVA_DRIVER_NAME=nvidia`, `no_hardware_cursors`.
- **Игры**: `allow_tearing`, `immediate`, отключение blur/shadow для fullscreen-игр.

---

## 🧰 Скрипты

| Скрипт | Назначение |
|---|---|
| `scripts/colors/*` | Генерация палитры Material из обоев |
| `scripts/ocr_translate_region.sh` | OCR + перевод области |
| `scripts/screen_ocr_translate.py` | OCR-движок |
| `scripts/watch_wallpaper_engine.sh` | Слежение за Wallpaper Engine |
| `scripts/sync_wallpaper_engine.py` | Синхронизация обоев WE |
| `scripts/lyrics/lyrics.py` | Текст песен |
| `scripts/musicRecognition/recognize-music.sh` | SongRec |
| `scripts/eq/equalizer.sh` | Эквалайзер |
| `scripts/theming/*` | GTK/Qt/иконки/курсоры |
| `scripts/thumbnails/*` | Превью обоев |
| `scripts/videos/record.sh` | Запись экрана |
| `scripts/keyring/*` | Разблокировка keyring |
| `scripts/hyprland/*` | Автозапуск, мониторы, бинды |

---

## 🤖 AI-интеграция

- `services/Ai.qml`, `services/ai/` — поддержка Gemini, OpenAI-совместимых API и Ollama.
- Промпты в `defaults/ai/prompts/`.
- AI-чат в левой боковой панели.
- API-ключи хранятся в keyring / переменных окружения, **не** в конфиге.

---

## 🇷🇺 Локализация

- Полный русский перевод: `config/quickshell/end4-pC/translations/ru_RU.json`.
- Переключение языка — в настройках оболочки.
- Горячие клавиши продублированы на кириллице (`Cyrillic_*`), поэтому работают при русской раскладке.
