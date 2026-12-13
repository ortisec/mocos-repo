#!/usr/bin/env bash
# =============================================================================
#  mocOS — instalador de apariencia
#  Reproduce el aspecto "mocOS" (moderno, suave y profesional) de forma
#  reproducible. Parte de usuario (sin sudo) + parte de sistema (con sudo).
#
#  Uso:  ./install.sh
# =============================================================================
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ASSETS="$REPO_DIR/assets"
CONFIGS="$REPO_DIR/configs"

# --- apariencia (edita aquí para cambiar el look) ---
THEME="Orchis-Light"
ICONS="elementary-xfce"
CURSOR="breeze_cursors"
FONT="Inter 10"
MONO="JetBrains Mono 10"

# usuario destino (si se lanza con sudo, se usa SUDO_USER; si no, el actual)
TARGET_USER="${SUDO_USER:-$USER}"
TARGET_HOME="$(getent passwd "$TARGET_USER" | cut -d: -f6)"

info() { printf '\033[1;34m[mocOS]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[mocOS]\033[0m %s\n' "$*"; }

# set_prop canal ruta tipo valor  -> crea o actualiza una propiedad xfconf
set_prop() {
  xfconf-query -c "$1" -p "$2" -n -t "$3" -s "$4" 2>/dev/null \
    || xfconf-query -c "$1" -p "$2" -s "$4" 2>/dev/null \
    || true
}

# ---------------------------------------------------------------------------
# 1) Generar fondos de pantalla
# ---------------------------------------------------------------------------
info "Generando fondos de pantalla..."
python3 "$ASSETS/gen_wallpaper.py"

# ---------------------------------------------------------------------------
# 2) Apariencia del usuario (xfconf) — requiere sesión gráfica activa
# ---------------------------------------------------------------------------
if command -v xfconf-query >/dev/null 2>&1 && [ -n "${DISPLAY:-}" ]; then
  info "Aplicando tema, iconos, fuente y cursor..."
  set_prop xsettings /Net/ThemeName          string "$THEME"
  set_prop xsettings /Net/IconThemeName      string "$ICONS"
  set_prop xsettings /Gtk/CursorThemeName    string "$CURSOR"
  set_prop xsettings /Gtk/FontName           string "$FONT"
  set_prop xsettings /Gtk/MonospaceFontName  string "$MONO"
  set_prop xsettings /Gtk/DecorationLayout   string "close,minimize,maximize:menu"
  set_prop xsettings /Xft/Antialias          int    1
  set_prop xsettings /Xft/Hinting            int    1
  set_prop xsettings /Xft/HintStyle          string "hintslight"
  set_prop xsettings /Xft/RGBA               string "rgb"

  set_prop xfwm4 /general/theme            string "$THEME"
  set_prop xfwm4 /general/button_layout    string "CHM|"
  set_prop xfwm4 /general/title_alignment  string "center"

  set_prop xfce4-panel /panels/dark-mode bool false
else
  warn "Sin sesión gráfica; se omiten los ajustes xfconf (se aplicarán los defaults de /etc/xdg)."
fi

# ---------------------------------------------------------------------------
# 3) Fondo de escritorio
# ---------------------------------------------------------------------------
BG_USER="$TARGET_HOME/.local/share/backgrounds/mocos"
mkdir -p "$BG_USER"
cp -f "$ASSETS/mocos-light.png" "$ASSETS/mocos-dark.png" "$BG_USER/" 2>/dev/null || true
if command -v xfconf-query >/dev/null 2>&1 && [ -n "${DISPLAY:-}" ]; then
  for m in monitor0 monitor1; do
    set_prop xfce4-desktop "/backdrop/screen0/$m/image-path"  string "$BG_USER/mocos-light.png"
    set_prop xfce4-desktop "/backdrop/screen0/$m/image-style" int    5
    set_prop xfce4-desktop "/backdrop/screen0/$m/image-show"  bool   true
  done
  xfdesktop --reload 2>/dev/null || true
fi

# ---------------------------------------------------------------------------
# 4) Terminal
# ---------------------------------------------------------------------------
info "Instalando configuración de terminal..."
mkdir -p "$TARGET_HOME/.config/xfce4/terminal"
cp -f "$CONFIGS/terminalrc" "$TARGET_HOME/.config/xfce4/terminal/terminalrc"

# ---------------------------------------------------------------------------
# 5) fastfetch (config; el logo se instala a nivel de sistema en root-install.sh)
# ---------------------------------------------------------------------------
info "Instalando fastfetch..."
mkdir -p "$TARGET_HOME/.config/fastfetch"
cp -f "$CONFIGS/fastfetch.jsonc" "$TARGET_HOME/.config/fastfetch/config.jsonc"

# ---------------------------------------------------------------------------
# 6) fastfetch al abrir terminal (.bashrc)
# ---------------------------------------------------------------------------
if [ -f "$TARGET_HOME/.bashrc" ] && ! grep -q 'fastfetch' "$TARGET_HOME/.bashrc"; then
  cat >> "$TARGET_HOME/.bashrc" <<'EOF'

# --- mocOS branding ---
if [ -n "$PS1" ] && command -v fastfetch >/dev/null 2>&1; then
  fastfetch
fi
EOF
fi

# ---------------------------------------------------------------------------
# 7) Parte de sistema (root)
# ---------------------------------------------------------------------------
info "Ejecutando configuración de sistema (pedirá contraseña de sudo)..."
sudo bash "$REPO_DIR/root-install.sh"

info "Terminado. Cierra sesión y vuelve a entrar (o reinicia) para ver el look mocOS completo."
