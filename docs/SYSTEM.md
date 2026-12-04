# 🖥️ Система и окружение

Снимок системы, на которой сняты скриншоты и собрана эта оболочка.

---

## Железо

| Компонент | Значение |
|---|---|
| Машина | MS-7E29 (1.0) |
| CPU | Intel Core i5-13400F (13th Gen) |
| GPU | NVIDIA GeForce RTX 4060 (AD107), драйвер NVIDIA |
| RAM | 15.45 GiB |
| Swap | 15.45 GiB |
| Диск `/` | 927.50 GiB, btrfs |
| Монитор | KTC AQ27H1, 2560×1440 @ 165 Гц (DP-1) |

---

## Софт

| Компонент | Версия |
|---|---|
| Дистрибутив | CachyOS (Arch-based, rolling) |
| Ядро | Linux 7.3.6-3-cachyos |
| Композитор | Hyprland 0.57.2-2.1 (Lua-конфиг) |
| Оболочка | Quickshell / `noctalia-qs` 0.0.12-2 |
| Qt | 6.12.1 |
| Шелл | fish + starship |
| Терминал | foot |
| Пакетов | ~1826 pacman + flatpak/nix |

---

## Ключевые пакеты

```
hyprland 0.57.2-2.1      noctalia-qs 0.0.12-2     qt6-base 6.12.1
pipewire                 wireplumber              networkmanager
bluez / bluez-utils      brightnessctl            playerctl
grim / slurp / swappy    hyprpicker               wl-clipboard / cliphist
ydotool / wtype          matugen                  cava
gpu-screen-recorder      mpvpaper                 hyprsunset
fish / starship          foot / fuzzel            dolphin / kate / firefox
```

Опционально: `tesseract` (+ `eng`, `rus`), `songrec`, `easyeffects`, `mission-center`, `hyprpaper`/`swww`.

---

## Что в репозитории

| Путь | Что это |
|---|---|
| `config/hypr/` | Hyprland Lua-конфиг (ключевое: `hyprland.lua`, `variables.lua`, `hyprland/keybinds.lua`, `hyprland/rules.lua`) |
| `config/caelestia/` | `hypr-user.lua` — NVIDIA, мониторы, автозапуск mpvpaper, игровые правила |
| `config/quickshell/end4-pC/` | Полный QML-шелл (панель, виджеты, настройки, сервисы, скрипты, переводы) |
| `config/illogical-impulse/config.json` | Настройки шелла: раскладка панели, виджеты, шрифты, тема |
| `screenshots/` | 9 скриншотов живой системы |
| `docs/` | Эта документация |

**Не входит** (по понятным причинам): видео-обои, аватар из кэша, API-ключи, личные файлы, кэш пресетов.

---

## Как всё запускается

1. Hyprland читает `~/.config/hypr/hyprland.lua`.
2. `hyprland.lua` подключает `variables.lua`, модули из `hyprland/` и `~/.config/caelestia/hypr-user.lua`.
3. `hyprland/execs.lua` на событии `hyprland.start` запускает:
   - keyring, polkit-агент;
   - `wl-paste` → `cliphist`;
   - `mpris-proxy`;
   - курсоры;
   - **`qs -c end4-pC -d`** — саму оболочку.
4. Шелл поднимает панель, виджеты, сервисы и регистрирует глобальные шорткаты `quickshell:*`.
5. `hypr-user.lua` дополнительно запускает `mpvpaper` с видео-обоями.

---

## Темизация

```
обои → matugen / generate_colors_material.py → scheme/current.lua + current.conf
     → MaterialThemeLoader.qml → панель, виджеты, Qt/GTK, терминал
```

- Палитра хранится в `config/hypr/scheme/current.lua` (для Hyprland) и `current.conf`.
- Шрифты: Google Sans Flex, Space Grotesk, Readex Pro, JetBrains Mono NF, Material Symbols Rounded.
- GTK: `adw-gtk3-dark`, иконки `breeze-dark-papirus`, курсор `sweet` 24px.

---

## Особенности и известные нюансы

- **Qt 6.12 vs 6.11**: `noctalia-qs` собран против Qt 6.11.2, а в системе 6.12.1. При старте будет предупреждение; на работу не влияет, но пакет стоит пересобрать.
- **Caelestia-глобалы**: в оригинальном конфиге яркость/медиа шли через `caelestia:*`. В этой версии они заменены на `quickshell:*` и `qs ipc call mpris …`, чтобы работать с end4-pC.
- **Видео-обои**: путь в `hypr-user.lua` указывает на личный файл. Замени на свой или отключи автозапуск `mpvpaper`.
- **Монитор**: в `hypr-user.lua` жёстко прописан `DP-1 2560x1440@165`. Поправь под свой.
- **NVIDIA**: блок в `hypr-user.lua` активируется автоматически только при наличии `/proc/driver/nvidia/version`.
- **Настройки шелла** лежат в `~/.config/illogical-impulse/config.json` — историческое имя от end-4, это нормально.

---

## Полезные команды

```bash
# перезагрузить Hyprland-конфиг
hyprctl reload

# перезапустить оболочку
qs -c end4-pC kill; qs -c end4-pC -d

# логи оболочки
qs -c end4-pC log          # или: tail -f /run/user/$UID/quickshell/by-id/*/log.qslog

# список глобальных шорткатов
hyprctl globalshortcuts

# IPC-команды оболочки
qs -c end4-pC ipc show

# проверить мониторы
hyprctl monitors

# скриншот
grim ~/Pictures/shot.png
```

---

## Безопасность

- В репозитории **нет** API-ключей, токенов и паролей.
- AI-ключи хранятся в keyring / переменных окружения.
- `config.json` содержит только настройки интерфейса (аватар, шрифты, раскладка).
- Перед публикацией кэш уведомлений и личные файлы не включались.
