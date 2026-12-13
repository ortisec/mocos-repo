# mocOS

Personalización completa de apariencia para una distro **mocOS** basada en
Debian 13 (trixie) + Xfce. Estética **moderna, suave y profesional** inspirada
en macOS (colores suaves, acento azul, bordes redondeados, paneles translúcidos).

## Qué incluye

- **Tema GTK** `Orchis-Light` · **Iconos** `elementary-xfce` · **Cursor** `breeze_cursors`
- **Fuentes** `Inter` (UI) y `JetBrains Mono` (terminal)
- **Fondos de pantalla** estilo macOS generados con Python (claro + oscuro)
- **Layout macOS**: barra superior + dock, botones de ventana a la izquierda,
  título centrado, paneles con fondo blanco translúcido
- **Terminal** configurada y **fastfetch** con logo `mocOS` al abrir shell
- **Branding** de sistema: `mocOS` en `/etc/os-release`, `/etc/issue`, `/etc/motd`
- **LightDM**, **GRUB** y **Plymouth** tematizados
- **Defaults globales** (`/etc/gtk-*`, `/etc/xdg/xfce4`) y plantilla `/etc/skel`
  para que los usuarios nuevos nazcan con el look mocOS

## Estructura

```
mocos-repo/
├── install.sh              # instalador principal (usuario + root)
├── root-install.sh         # parte de sistema (root)
├── assets/
│   ├── gen_wallpaper.py    # genera los fondos (claro/oscuro)
│   ├── logo.txt            # logo mocOS (plano)
│   └── logo-color.txt      # logo mocOS (con color, para fastfetch)
├── configs/
│   ├── terminalrc          # configuración de xfce4-terminal
│   └── fastfetch.jsonc     # configuración de fastfetch
├── .gitignore
└── README.md
```

## Uso

```bash
cd mocos-repo
./install.sh
```

El script:
1. Genera los fondos de pantalla (`assets/*.png`).
2. Aplica la apariencia al usuario actual (requiere sesión gráfica Xfce activa).
3. Instala la configuración de terminal y fastfetch.
4. Pide `sudo` y ejecuta `root-install.sh` (paquetes + archivos de sistema).

Tras ejecutarlo, **cierra sesión y vuelve a entrar** (o reinicia) para verlo todo.

## Personalizar

Edita las variables al inicio de `install.sh`:

```bash
THEME="Orchis-Light"      # cambiar a Orchis-Dark para modo oscuro
ICONS="elementary-xfce"   # o papirus-icon-theme
CURSOR="breeze_cursors"
FONT="Inter 10"
MONO="JetBrains Mono 10"
```

Para un **modo oscuro**, además cambia:
- `install.sh`: `THEME="Orchis-Dark"` y el `dark-mode` del panel a `true`.
- `configs/fastfetch.jsonc`: puedes usar `logo-color.txt` con otro color.
- `root-install.sh`: el `background` de LightDM y `GRUB_BACKGROUND` (usar
  `mocos-dark.png`).

El color de acento del logo está en `configs/fastfetch.jsonc`
(`"color": { "1": "38;2;76;155;232" }` = `#4C9BE8`).

## Inicializar el repositorio git

```bash
cd mocos-repo
git init
git add .
git commit -m "mocOS: personalización de apariencia"
```

Los fondos generados (`assets/*.png`) están en `.gitignore`; si prefieres
versionarlos, elimina esa línea.

## Notas

- `root-install.sh` se puede ejecutar por separado: `sudo bash root-install.sh`.
- El instalador es idempotente: se puede volver a ejecutar sin romper nada.
