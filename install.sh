#!/usr/bin/env bash
# Qubert Shell — installer
# Copies the rice into ~/.config, keeping a backup of anything it replaces.
set -euo pipefail

SRC="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
DEST="${XDG_CONFIG_HOME:-$HOME/.config}"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP="$HOME/.config-backup-$STAMP"

say()  { printf '\033[1;36m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[!]\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m[x]\033[0m %s\n' "$*" >&2; exit 1; }

[ -d "$SRC/config" ] || die "config/ not found — run this script from the repo root."

backup() {
    local rel="$1"
    local dst="$DEST/$rel"
    [ -e "$dst" ] || return 0
    mkdir -p "$BACKUP/$(dirname "$rel")"
    cp -a "$dst" "$BACKUP/$rel"
    warn "backup: $dst -> $BACKUP/$rel"
}

install_dir() {
    local rel="$1"
    local src="$SRC/config/$rel"
    local dst="$DEST/$rel"
    [ -d "$src" ] || return 0
    backup "$rel"
    mkdir -p "$dst"
    cp -a "$src/." "$dst/"
    say "installed: $dst"
}

install_file() {
    local rel="$1"
    local src="$SRC/config/$rel"
    local dst="$DEST/$rel"
    [ -f "$src" ] || return 0
    backup "$rel"
    mkdir -p "$(dirname "$dst")"
    cp -a "$src" "$dst"
    say "installed: $dst"
}

echo
say "Qubert Shell installer"
say "source: $SRC"
say "target: $DEST"
echo

# --- dependencies (warning only) -------------------------------------------
missing=()
for bin in hyprctl qs grim slurp swappy cliphist wl-paste matugen; do
    command -v "$bin" >/dev/null 2>&1 || missing+=("$bin")
done
if [ "${#missing[@]}" -gt 0 ]; then
    warn "missing binaries: ${missing[*]}"
    warn "install the dependencies listed in README.md before logging in."
fi

# --- configs ----------------------------------------------------------------
install_dir  "hypr"
install_dir  "caelestia"
install_dir  "quickshell/end4-pC"
install_file "illogical-impulse/config.json"

echo
say "Done."
echo
cat <<EOF
Next steps:
  1. Edit ~/.config/hypr/hypr-user.lua  (monitor, NVIDIA, wallpaper path)
  2. Edit ~/.config/hypr/variables.lua  (default apps, gaps, keybinds)
  3. Apply:
       hyprctl reload
       qs -c end4-pC -d
     or log out and back into Hyprland.

Backup (if anything was replaced): $BACKUP
EOF
