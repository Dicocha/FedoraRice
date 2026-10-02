#!/usr/bin/env bash
#
# execute.sh — Aprovisiona el entorno del rice.
#
# Instala paquetes, Oh My Zsh y sus plugins, y aplica lo que depende del
# escritorio (fondo de pantalla y distribución de teclado).
#
# Este script NO crea los symlinks de configuración: de eso se encarga
# install.sh, usando stow. Si clonaste el repo a mano, corre install.sh.
#
# Detecta si estás en GNOME o KDE Plasma y ejecuta solo la rama que aplica.
# Lo de la terminal (alacritty, zsh, starship, tmux, fastfetch, fuentes) es
# idéntico en ambos porque vive en ~/.config con formato XDG estándar.

# Abortar si algún comando falla de forma inesperada.
# IMPORTANTE: esto va antes del primer comando real. Si lo dejas despues,
# el script sigue avanzando aunque dnf o git fallen.
set -euo pipefail

# --- Deteccion de escritorio ---------------------------------------------
# XDG_CURRENT_DESKTOP trae algo como "GNOME", "KDE" o "KDE:Plasma".
if [[ "${XDG_CURRENT_DESKTOP:-}" == *KDE* ]]; then
    DESKTOP="KDE"
elif [[ "${XDG_CURRENT_DESKTOP:-}" == *GNOME* ]]; then
    DESKTOP="GNOME"
else
    DESKTOP="OTRO"
fi

# El fondo vive en assets/ y lo enlaza stow. Debe existir antes de usarlo.
WALLPAPER="$HOME/.local/share/backgrounds/background.webp"
ICON_SRC="$HOME/.local/share/icons/icon.svg"

echo "🚀 Iniciando aprovisionamiento... (escritorio detectado: $DESKTOP)"

# -------------------------------------------------------------------------
# 1. PAQUETES DEL SISTEMA
# -------------------------------------------------------------------------
echo "📦 Instalando paquetes..."
sudo dnf install -y \
    alacritty tmux zsh starship fastfetch neovim ranger btop eza bat fzf zoxide \
    stow

# -------------------------------------------------------------------------
# 2. OH MY ZSH Y PLUGINS
# -------------------------------------------------------------------------
if [ ! -d "$HOME/.oh-my-zsh" ]; then
    echo "📦 Instalando Oh My Zsh..."
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
fi

ZSH_CUSTOM="$HOME/.oh-my-zsh/custom"

if [ ! -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ]; then
    echo "🔌 Descargando zsh-autosuggestions..."
    git clone --depth 1 https://github.com/zsh-users/zsh-autosuggestions "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
fi

if [ ! -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ]; then
    echo "🔌 Descargando zsh-syntax-highlighting..."
    git clone --depth 1 https://github.com/zsh-users/zsh-syntax-highlighting.git "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
fi

# -------------------------------------------------------------------------
# 3. TIPOGRAFIAS
# -------------------------------------------------------------------------
echo "🔤 Actualizando caché de fuentes..."
fc-cache -fv

# -------------------------------------------------------------------------
# 4. DISTRIBUCION DE TECLADO (US / Latam)
# -------------------------------------------------------------------------
# Cada escritorio lo guarda en un lugar distinto:
#   GNOME -> gsettings (base de datos de GNOME)
#   KDE   -> ~/.config/kxkbrc (archivo, y ya viene en el paquete kde/ de stow)
case "$DESKTOP" in
    KDE)
        echo "⌨️  Teclado: lo aplica el paquete kde/ de stow (kxkbrc). No hace falta nada aquí."
        ;;
    GNOME)
        echo "⌨️  Configurando teclado (US / Latam) via gsettings..."
        gsettings set org.gnome.desktop.input-sources sources "[('xkb', 'us'), ('xkb', 'latam')]"
        ;;
    *)
        echo "⚠️  Escritorio no reconocido ($DESKTOP). No se toca el teclado."
        echo "    Si usas GNOME: corre  gsettings set org.gnome.desktop.input-sources sources \"[('xkb','us'),('xkb','latam')]\""
        echo "    Si usas KDE:   aplica el paquete kde/ con  stow kde"
        ;;
esac

# -------------------------------------------------------------------------
# 5. FONDO DE PANTALLA
# -------------------------------------------------------------------------
if [ ! -f "$WALLPAPER" ]; then
    echo "⚠️  No se encontró $WALLPAPER. ¿Corriste './install.sh' para hacer stow de assets?"
elif [ "$DESKTOP" = "KDE" ]; then
    # plasma-apply-wallpaperimage viene en plasma-workspace y necesita que
    # haya una sesión Plasma corriendo; si no, falla. Avisamos en vez de romper.
    if ! command -v plasma-apply-wallpaperimage > /dev/null 2>&1; then
        echo "⚠️  plasma-apply-wallpaperimage no está instalado. Instala plasma-workspace y reintenta."
    elif ! pgrep -x plasmashell > /dev/null 2>&1; then
        echo "⚠️  No hay sesión Plasma corriendo: no puedo aplicar el fondo."
        echo "    Aplícalo manualmente con:"
        echo "    plasma-apply-wallpaperimage --fill-mode preserveAspectCrop \"$WALLPAPER\""
    else
        echo "🖼️  Aplicando fondo de pantalla (KDE)..."
        plasma-apply-wallpaperimage --fill-mode preserveAspectCrop "$WALLPAPER"
    fi
elif [ "$DESKTOP" = "GNOME" ]; then
    echo "🖼️  Aplicando fondo de pantalla (GNOME)..."
    gsettings set org.gnome.desktop.background picture-uri "file://$WALLPAPER"
    gsettings set org.gnome.desktop.background picture-uri-dark "file://$WALLPAPER"
    # 'zoom' escala la imagen sin deformarla
    gsettings set org.gnome.desktop.background picture-options 'zoom'
else
    echo "⚠️  Escritorio no reconocido ($DESKTOP). No se aplica el fondo."
    echo "    Puedes ponerlo a mano desde Ajustes."
fi

# -------------------------------------------------------------------------
# 6. ICONO DE PERFIL DE USUARIO
# -------------------------------------------------------------------------
# AccountsService es un servicio del sistema, no de GNOME: KDE tambien lo usa,
# asi que este bloque aplica igual en los dos escritorios.
if [ -f "$ICON_SRC" ]; then
    USER_NAME=$(whoami)
    ICON_DEST="/var/lib/AccountsService/icons/$USER_NAME"
    echo "👤 Configurando avatar de usuario..."
    sudo cp "$ICON_SRC" "$ICON_DEST"
    sudo chmod 644 "$ICON_DEST"
    sudo dbus-send --system --dest=org.freedesktop.Accounts \
        --type=method_call /org/freedesktop/Accounts/User$(id -u) \
        org.freedesktop.Accounts.User.SetIconFile string:"$ICON_DEST"
else
    echo "⚠️  No se encontró icon.svg en $ICON_SRC."
fi

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✅ Entorno aprovisionado."
echo "   Las configs de la terminal se aplicaron por stow (install.sh)."
echo "   Abre una terminal nueva para ver el prompt."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"