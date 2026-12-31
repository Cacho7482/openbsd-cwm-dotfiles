#!/bin/sh

export XDG_RUNTIME_DIR="/tmp/run/user/$(id -u)"
mkdir -p "$XDG_RUNTIME_DIR" && chmod 0700 "$XDG_RUNTIME_DIR"

#        1. Si es sesión local (VMware), forzamos 1600x900
#if [ -z "$SSH_CONNECTION" ]; then
#    xrandr --output default --mode 1600x900
#fi

#        2. Elegimos el fondo según la resolución activa
#if xrandr | grep -q "current 1920 x 1080"; then
#    feh --no-fehbg --bg-center ~/Downloads/wallhaven-3qrdr6_1920x1080.png &
#else
#    feh --no-fehbg --bg-center ~/Downloads/wallhaven-3qrdr6_1600x900.png &
#fi

~/.fehbg &
exec cwm
