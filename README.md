# Dotfiles CWM (OpenBSD)

Repo personal con mis dotfiles/configs de CWM en OpenBSD, más un instalador.

## Contenido

- `home/` -> archivos de configuración (se copian a `$HOME`)
  - `.cwmrc`, `.xsession`, `.Xdefaults`, `.profile`, `.kshrc`, `.fehbg`
  - `.config/qutebrowser/{config.py,autoconfig.yml,quickmarks,bookmarks/urls}`
- `bin/pfetch` -> binario de `pfetch` (se copia a `/usr/local/bin/pfetch`)
- `packages.txt` -> lista de paquetes
- `install.sh` -> instala paquetes (hardcodeados) y copia configs
- `backup.sh` -> genera un backup comprimido (aparte del instalador)

## Instalación (en OpenBSD, como `nacho`)

```sh
git clone https://github.com/Cacho7482/openbsd-cwm-dotfiles.git ~/dotfiles-cwm
cd ~/dotfiles-cwm
chmod +x install.sh backup.sh
./install.sh
```

El instalador usa `doas` para:
- `pkg_add` de paquetes (incluye `st--scrollback` para evitar ambigüedad de sabores)
- copiar `pfetch` a `/usr/local/bin/`

Modo simulación (no hace cambios):

```sh
./install.sh --dry-run
```

## Backup (aparte del instalador)

Genera `backups/dotfiles-backup-YYYYmmdd-HHMMSS.tar.gz` con:
- `packages.txt`
- los archivos de configuración actuales (los listados arriba)
- `bin/pfetch` (si existe en el sistema)

```sh
./backup.sh
```

## Notas

- Después de instalar, reiniciá la sesión X/CWM para aplicar `.cwmrc` y `.xsession`.
- Los paquetes hardcodeados en `install.sh` son la lista manual detectada (ajustada): `amd-firmware btop catclock dconf feh git gmake nano quirks rofi st--scrollback` (sin `qutebrowser`, `fastfetch`, `htop`).
