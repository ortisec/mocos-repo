#!/usr/bin/env bash
# =============================================================================
#  mocOS — parte de sistema (root)
#  Instala paquetes y configura /etc (branding, GTK, XFCE, LightDM, GRUB,
#  Plymouth, /etc/skel). Invocado por install.sh o manualmente:
#      sudo bash root-install.sh
# =============================================================================
set -eu
# Nota: sin `pipefail`. `grep -q` cierra el pipe al coincidir, lo que provoca
# SIGPIPE (141) en el productor (fc-list, plymouth). Con pipefail eso se
# interpretaría como fallo. Por eso usamos solo `set -eu`.

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ASSETS="$REPO_DIR/assets"
CONFIGS="$REPO_DIR/configs"

BG_DIR="/usr/share/backgrounds/mocos"
SHARE_DIR="/usr/share/mocos"

log() { printf '\033[1;34m[mocOS]\033[0m %s\n' "$*"; }
err() { printf '\033[1;31m[mocOS]\033[0m %s\n' "$*"; }

if [ "$(id -u)" -ne 0 ]; then
  err "Este script debe ejecutarse como root:  sudo bash root-install.sh"
  exit 1
fi

# ---------------------------------------------------------------------------
# 1) Paquetes
# ---------------------------------------------------------------------------
log "Instalando paquetes..."
apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y \
  orchis-gtk-theme \
  elementary-xfce-icon-theme \
  breeze-cursor-theme \
  fonts-inter \
  fonts-jetbrains-mono \
  gtk2-engines-murrine \
  plymouth-themes \
  fastfetch \
  xfce4-whiskermenu-plugin

# ---------------------------------------------------------------------------
# 2) Fondos y logo compartidos
# ---------------------------------------------------------------------------
log "Copiando fondos y logo a $BG_DIR y $SHARE_DIR ..."
mkdir -p "$BG_DIR" "$SHARE_DIR"
cp -f "$ASSETS/mocos-light.png" "$ASSETS/mocos-dark.png" "$BG_DIR/" 2>/dev/null || true
cp -f "$ASSETS/logo.txt"       "$SHARE_DIR/mocos-logo-plain.txt"
cp -f "$ASSETS/logo-color.txt" "$SHARE_DIR/mocos-logo.txt"

# ---------------------------------------------------------------------------
# 3) Identidad / branding
# ---------------------------------------------------------------------------
log "Configurando identidad mocOS..."
cat > /etc/os-release <<'EOF'
PRETTY_NAME="mocOS GNU/Linux 13 (trixie)"
NAME="mocOS"
VERSION_ID="13"
VERSION="13 (trixie)"
VERSION_CODENAME=trixie
ID=mocos
ID_LIKE=debian
HOME_URL="https://www.debian.org/"
SUPPORT_URL="https://www.debian.org/support"
BUG_REPORT_URL="https://bugs.debian.org/"
EOF

cat > /etc/lsb-release <<'EOF'
DISTRIB_ID=mocOS
DISTRIB_RELEASE=13
DISTRIB_CODENAME=trixie
DISTRIB_DESCRIPTION="mocOS GNU/Linux 13 (trixie)"
EOF

{ cat "$ASSETS/logo.txt"; printf '\n\nmocOS GNU/Linux 13 \\n \\l\n\n'; } > /etc/issue
{ cat "$ASSETS/logo.txt"; printf '\n\n  Bienvenido a mocOS — GNU/Linux moderno, suave y profesional.\n\n'; } > /etc/motd

# ---------------------------------------------------------------------------
# 4) Defaults GTK a nivel de sistema
# ---------------------------------------------------------------------------
log "Escribiendo defaults GTK..."
mkdir -p /etc/gtk-3.0 /etc/gtk-4.0
for d in /etc/gtk-3.0 /etc/gtk-4.0; do
  cat > "$d/settings.ini" <<'EOF'
[Settings]
gtk-theme-name=Orchis-Light
gtk-icon-theme-name=elementary-xfce
gtk-font-name=Inter 10
gtk-cursor-theme-name=breeze_cursors
gtk-cursor-theme-size=24
EOF
done

# ---------------------------------------------------------------------------
# 5) Defaults XFCE a nivel de sistema (usuarios nuevos)
# ---------------------------------------------------------------------------
log "Escribiendo defaults XFCE (xsettings + xfwm4 + terminal)..."
mkdir -p /etc/xdg/xfce4/xfconf/xfce-perchannel-xml /etc/xdg/xfce4/terminal
cat > /etc/xdg/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xsettings" version="1.0">
  <property name="Net" type="empty">
    <property name="ThemeName" type="string" value="Orchis-Light"/>
    <property name="IconThemeName" type="string" value="elementary-xfce"/>
  </property>
  <property name="Gtk" type="empty">
    <property name="CursorThemeName" type="string" value="breeze_cursors"/>
    <property name="FontName" type="string" value="Inter 10"/>
    <property name="MonospaceFontName" type="string" value="JetBrains Mono 10"/>
    <property name="DecorationLayout" type="string" value="close,minimize,maximize:menu"/>
  </property>
  <property name="Xft" type="empty">
    <property name="Antialias" type="int" value="1"/>
    <property name="Hinting" type="int" value="1"/>
    <property name="HintStyle" type="string" value="hintslight"/>
    <property name="RGBA" type="string" value="rgb"/>
  </property>
</channel>
EOF

cat > /etc/xdg/xfce4/xfconf/xfce-perchannel-xml/xfwm4.xml <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xfwm4" version="1.0">
  <property name="general" type="empty">
    <property name="theme" type="string" value="Orchis-Light"/>
  </property>
</channel>
EOF

cp -f "$CONFIGS/terminalrc" /etc/xdg/xfce4/terminal/terminalrc

# ---------------------------------------------------------------------------
# 6) Plantilla de usuario nuevo (/etc/skel)
# ---------------------------------------------------------------------------
log "Preparando /etc/skel..."
mkdir -p /etc/skel/.config/xfce4/terminal /etc/skel/.config/fastfetch
cp -f "$CONFIGS/terminalrc"     /etc/skel/.config/xfce4/terminal/terminalrc
cp -f "$CONFIGS/fastfetch.jsonc" /etc/skel/.config/fastfetch/config.jsonc

# ---------------------------------------------------------------------------
# 7) LightDM (pantalla de login)
# ---------------------------------------------------------------------------
log "Configurando LightDM..."
cat > /etc/lightdm/lightdm-gtk-greeter.conf <<EOF
[greeter]
theme-name=Orchis-Light
icon-theme-name=elementary-xfce
font-name=Inter 11
cursor-theme-name=breeze_cursors
background=$BG_DIR/mocos-light.png
user-background=false
position=50%,45%
clock-format=%a %d %b, %H:%M
EOF

# ---------------------------------------------------------------------------
# 8) GRUB
# ---------------------------------------------------------------------------
log "Configurando GRUB..."
cat > /etc/default/grub <<EOF
GRUB_DEFAULT=0
GRUB_TIMEOUT=5
GRUB_DISTRIBUTOR="mocOS"
GRUB_CMDLINE_LINUX_DEFAULT="quiet"
GRUB_CMDLINE_LINUX=""
GRUB_BACKGROUND="$BG_DIR/mocos-dark.png"
GRUB_COLOR_NORMAL="white/black"
GRUB_COLOR_HIGHLIGHT="light-cyan/black"
EOF
update-grub

# ---------------------------------------------------------------------------
# 9) Plymouth (splash de arranque)
# ---------------------------------------------------------------------------
log "Configurando Plymouth..."
PLY_THEME=""
for t in solar spinner glow; do
  if plymouth-set-default-theme -l 2>/dev/null | grep -qx "$t"; then PLY_THEME="$t"; break; fi
done
if [ -n "$PLY_THEME" ]; then
  plymouth-set-default-theme -R "$PLY_THEME"
  log "Tema Plymouth: $PLY_THEME"
else
  err "No se encontró tema Plymouth disponible; se conserva el actual."
fi
update-initramfs -u

# ---------------------------------------------------------------------------
# 10) Verificación
# ---------------------------------------------------------------------------
log "Verificando..."
echo "----------------------------------------------"
for d in /usr/share/themes/Orchis-Light /usr/share/icons/elementary-xfce /usr/share/icons/breeze_cursors; do
  [ -e "$d" ] && echo "OK  $d" || echo "FALTA  $d"
done
fc-list | grep -qi "Inter"         && echo "OK  fuente Inter"            || echo "FALTA  fuente Inter"
fc-list | grep -qi "JetBrains Mono" && echo "OK  fuente JetBrains Mono"   || echo "FALTA  fuente JetBrains Mono"
echo "----------------------------------------------"

log "Terminado. Cierra sesión y vuelve a entrar (o reinicia)."
