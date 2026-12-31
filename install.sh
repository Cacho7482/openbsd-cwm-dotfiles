#!/bin/sh
# install.sh - Instalador de dotfiles CWM/OpenBSD (paquetes + configs)
# Ejecutar como usuario normal (ej: nacho). Los pasos privilegiados usan doas.
# Uso:
#   ./install.sh            # instala paquetes + copia configs
#   ./install.sh --dry-run  # muestra lo que haría, sin cambios

set -eu

DRY_RUN=0
if [ "${1:-}" = "--dry-run" ]; then
  DRY_RUN=1
fi

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
HOME_DIR="${HOME:-}"
if [ -z "$HOME_DIR" ]; then
  echo "ERROR: HOME no está definido." >&2
  exit 1
fi

# Paquetes hardcodeados (lista manual detectada, ajustada)
# - se sacaron: qutebrowser fastfetch htop
# - st usa el sabor scrollback
PKGS="amd-firmware btop catclock dconf feh git gmake nano quirks rofi st--scrollback"

log() { printf '%s\n' "$*"; }
run() {
  if [ "$DRY_RUN" -eq 1 ]; then
    log "[dry-run] $*"
  else
    log "+ $*"
    "$@"
  fi
}

need_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "ERROR: falta el comando requerido: $1" >&2
    exit 1
  fi
}

need_cmd doas
need_cmd pkg_add
need_cmd cp
need_cmd mkdir
need_cmd chmod

log "==> Instalador dotfiles CWM/OpenBSD"
log "    repo: $SCRIPT_DIR"
log "    home: $HOME_DIR"
log ""

log "==> [1/3] Instalando paquetes (doas pkg_add)..."
# pkg_add es idempotente en la práctica (si ya está, lo informa); -I evita ambigüedad de sabores
run doas pkg_add -I $PKGS
log ""

log "==> [2/3] Instalando binario pfetch..."
PFETCH_SRC="$SCRIPT_DIR/bin/pfetch"
PFETCH_DST="/usr/local/bin/pfetch"
if [ ! -f "$PFETCH_SRC" ]; then
  echo "ERROR: no se encontró $PFETCH_SRC" >&2
  exit 1
fi
run doas cp "$PFETCH_SRC" "$PFETCH_DST"
run doas chmod 755 "$PFETCH_DST"
log ""

log "==> [3/3] Copiando archivos de configuración a \$HOME..."
# Archivos en $HOME
copy_file() {
  src="$1"
  dst="$2"
  mode="$3"
  if [ ! -f "$src" ]; then
    echo "AVISO: falta $src, se omite" >&2
    return 0
  fi
  dst_dir=$(dirname -- "$dst")
  run mkdir -p "$dst_dir"
  run cp -f "$src" "$dst"
  run chmod "$mode" "$dst"
}

copy_file "$SCRIPT_DIR/home/.cwmrc"      "$HOME_DIR/.cwmrc"      644
copy_file "$SCRIPT_DIR/home/.xsession"    "$HOME_DIR/.xsession"    755
copy_file "$SCRIPT_DIR/home/.Xdefaults"   "$HOME_DIR/.Xdefaults"   644
copy_file "$SCRIPT_DIR/home/.profile"     "$HOME_DIR/.profile"     644
copy_file "$SCRIPT_DIR/home/.kshrc"       "$HOME_DIR/.kshrc"       644
copy_file "$SCRIPT_DIR/home/.fehbg"       "$HOME_DIR/.fehbg"       755

# Config de qutebrowser
copy_file "$SCRIPT_DIR/home/.config/qutebrowser/config.py"       "$HOME_DIR/.config/qutebrowser/config.py"       644
copy_file "$SCRIPT_DIR/home/.config/qutebrowser/autoconfig.yml"   "$HOME_DIR/.config/qutebrowser/autoconfig.yml"   644
copy_file "$SCRIPT_DIR/home/.config/qutebrowser/quickmarks"       "$HOME_DIR/.config/qutebrowser/quickmarks"       644
copy_file "$SCRIPT_DIR/home/.config/qutebrowser/bookmarks/urls"   "$HOME_DIR/.config/qutebrowser/bookmarks/urls"   644

log ""
log "Listo."
log "Notas:"
log " - Reinicia la sesión X/CWM para aplicar cambios (.xsession/.cwmrc)."
log " - Si usas xenodm, asegúrate de que ~/.xsession sea ejecutable (ya aplicado)."
log " - pfetch quedó en /usr/local/bin/pfetch."