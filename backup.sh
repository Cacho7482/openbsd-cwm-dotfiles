#!/bin/sh
# backup.sh - Backup APARTE del instalador
# Genera un .tar.gz con:
#   - packages.txt (lista de paquetes a instalar)
#   - los archivos de configuración actuales del sistema ($HOME y pfetch)
# Uso:
#   ./backup.sh
# Salida:
#   ./backups/dotfiles-backup-YYYYmmdd-HHMMSS.tar.gz

set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
HOME_DIR="${HOME:-}"
if [ -z "$HOME_DIR" ]; then
  echo "ERROR: HOME no está definido." >&2
  exit 1
fi

TS=$(date +%Y%m%d-%H%M%S)
OUT_DIR="$SCRIPT_DIR/backups"
WORK="$OUT_DIR/dotfiles-backup-$TS"
ARCHIVE="$OUT_DIR/dotfiles-backup-$TS.tar.gz"

mkdir -p "$WORK/home/.config/qutebrowser/bookmarks" "$WORK/bin"

copy_if_exists() {
  src="$1"
  dst="$2"
  if [ -e "$src" ]; then
    mkdir -p "$(dirname -- "$dst")"
    cp -p "$src" "$dst"
    echo "  + $src"
  else
    echo "  - (no existe) $src"
  fi
}

echo "==> Creando backup en: $ARCHIVE"
echo "==> Copiando lista de paquetes..."
cp -p "$SCRIPT_DIR/packages.txt" "$WORK/packages.txt"

echo "==> Copiando archivos de configuración..."
copy_if_exists "$HOME_DIR/.cwmrc"      "$WORK/home/.cwmrc"
copy_if_exists "$HOME_DIR/.xsession"    "$WORK/home/.xsession"
copy_if_exists "$HOME_DIR/.Xdefaults"   "$WORK/home/.Xdefaults"
copy_if_exists "$HOME_DIR/.profile"     "$WORK/home/.profile"
copy_if_exists "$HOME_DIR/.kshrc"       "$WORK/home/.kshrc"
copy_if_exists "$HOME_DIR/.fehbg"       "$WORK/home/.fehbg"

copy_if_exists "$HOME_DIR/.config/qutebrowser/config.py"       "$WORK/home/.config/qutebrowser/config.py"
copy_if_exists "$HOME_DIR/.config/qutebrowser/autoconfig.yml"   "$WORK/home/.config/qutebrowser/autoconfig.yml"
copy_if_exists "$HOME_DIR/.config/qutebrowser/quickmarks"       "$WORK/home/.config/qutebrowser/quickmarks"
copy_if_exists "$HOME_DIR/.config/qutebrowser/bookmarks/urls"   "$WORK/home/.config/qutebrowser/bookmarks/urls"

# binario pfetch (si existe en el sistema)
copy_if_exists "/usr/local/bin/pfetch" "$WORK/bin/pfetch"

echo "==> Empaquetando..."
tar -C "$OUT_DIR" -czf "$ARCHIVE" "dotfiles-backup-$TS"
rm -rf "$WORK"

echo "==> Backup listo: $ARCHIVE"