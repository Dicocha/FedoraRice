#!/usr/bin/env bash
#
# install.sh — Deja el rice funcionando en esta máquina.
#
# Uso:
#   git clone https://github.com/Dicocha/FedoraRice.git ~/linux-dotfiles
#   cd ~/linux-dotfiles
#   ./install.sh
#
# Qué hace, en orden:
#   1. Verifica que estén git y stow.
#   2. Instala opencode si no está (agente de IA para la terminal).
#   3. Hace stow de todos los paquetes, creando los symlinks desde ~/.config.
#   4. Ejecuta execute.sh (paquetes dnf, Oh My Zsh, fondo, teclado, avatar).

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  FedoraRice — instalación"
echo "  $REPO_DIR"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# --- 1. Dependencias -----------------------------------------------------
missing=()
command -v git  > /dev/null 2>&1 || missing+=("git")
command -v stow > /dev/null 2>&1 || missing+=("stow")

if [ ${#missing[@]} -gt 0 ]; then
    echo "❌ Faltan herramientas: ${missing[*]}"
    echo "   Instálalas con:  sudo dnf install -y ${missing[*]}"
    exit 1
fi

# --- 2. opencode ----------------------------------------------------------
# Agente de IA para la terminal. El instalador oficial deja el binario en
# ~/.opencode/bin, que es justo la ruta que .zshrc agrega al PATH, asi que no
# hay que hacer nada mas.
#
# No es un paquete de dnf ni un paquete de stow: se instala con su propio
# script, que es lo que se hace aqui. Es idempotente: si ya esta, no lo toca.
if command -v opencode > /dev/null 2>&1; then
    echo "🤖 opencode ya instalado ($(opencode --version 2>/dev/null | head -1))."
elif ! command -v curl > /dev/null 2>&1; then
    # Sin curl no hay instalador. Avisamos en vez de abortar: el resto del
    # rice no depende de opencode.
    echo "⚠️  Falta curl, no puedo instalar opencode."
    echo "   Instálalo con:  sudo dnf install -y curl"
    echo "   Después:        curl -fsSL https://opencode.ai/install | bash"
else
    echo "🤖 Instalando opencode..."
    if curl -fsSL https://opencode.ai/install | bash; then
        echo "   Listo."
    else
        echo "   ⚠️  No se pudo instalar. Puedes reintentarlo con:"
        echo "      curl -fsSL https://opencode.ai/install | bash"
    fi
fi

# --- 3. Symlinks con stow ------------------------------------------------
# Cada paquete es una carpeta que guarda un archivo en la ruta donde la app
# lo busca. stow crea un symlink desde esa ruta hasta el repo.
#
# OJO 1: stow NO acepta barras en el nombre del paquete. "stow Terminal/zsh"
# falla con "Slashes are not permitted in package names". Por eso usamos
# --dir=Terminal y nombramos solo "zsh".
#
# OJO 2: --target es OBLIGATORIO aquí. Según el manual de stow, usar
# --dir=DIR hace que el target por defecto pase a ser "el padre de DIR".
# Con --dir=Terminal, el target por defecto sería el propio repo, y stow
# crearía .config/ DENTRO del repo con symlinks que se apuntan entre sí.
# Por eso forzamos --target="$HOME" siempre.
STOW_GRUPOS=(
    "--dir=Terminal alacritty bat btop fastfetch nvim ranger starship tmux zsh"
    "assets"
    "fonts"
    "kde"
)

# stow no reemplaza un archivo que ya existe como archivo real (solo como
# symlink). Eso pasa cuando la app ya había creado su config por su cuenta, o
# cuando vienes de una instalación anterior sin stow. Hay dos niveles:
#
#   - Conflicto: el ARCHIVO final ya existe y no es symlink. stow lo omite y
#     te queda la mitad de tu config en el repo y la otra mitad en tu home.
#     Abortamos para que decidas tú.
#   - Aviso: un DIRECTORIO intermedio existe como carpeta real y tiene archivos
#     que no son del repo. stow no se queja, mete los symlinks dentro y deja
#     tus archivos viejos ahí conviviendo. Funciona, pero avisa.
echo "🔍 Revisando conflictos..."
conflictos=()
avisos=()

# Recorre cada archivo del paquete y revisa su ruta nivel por nivel.
# Para Terminal/nvim el archivo es .config/nvim/init.lua y hay que mirar:
#   .config           -> nivel intermedio (casi siempre existe: solo aviso)
#   .config/nvim      -> nivel intermedio (puede tener tu config: aviso)
#   .config/nvim/init.lua -> archivo final (si existe real: conflicto)
revisar() {
    local pkg_dir="$REPO_DIR/$1"
    [ -d "$pkg_dir" ] || return 0
    local f rel destino comp

    while IFS= read -r -d '' f; do
        rel="${f#"$pkg_dir"/}"          # p.ej. .config/nvim/init.lua
        local -a partes=()
        IFS='/' read -r -a partes <<< "$rel"

        destino="$HOME"
        local i
        for i in "${!partes[@]}"; do
            comp="${partes[$i]}"
            destino="$destino/$comp"

            if [ -L "$destino" ]; then
                break                     # ya es symlink: todo bien
            fi
            if [ ! -e "$destino" ]; then
                break                     # no existe: stow lo creará
            fi

            if [ -d "$destino" ]; then
                # Directorio real. Si es intermedio y tiene contenido ajeno,
                # avisamos; si es el nivel final, el archivo real es conflicto.
                # Se ignoran las carpetas contenedores estándar del XDG, que
                # siempre existen y no son un problema.
                case "$destino" in
                    "$HOME/.config"|"$HOME/.local"|"$HOME/.local/share") continue ;;
                esac
                if [ "$i" -lt "${#partes[@]}" ] && [ -n "$(ls -A "$destino" 2>/dev/null)" ]; then
                    avisos+=("$destino")
                fi
                continue
            fi

            # Archivo real existente (no symlink) en el nivel final.
            conflictos+=("$destino")
            break
        done
    done < <(find "$pkg_dir" \( -type f -o -type l \) -print0 2>/dev/null)
}

for grupo in "${STOW_GRUPOS[@]}"; do
    # El grupo puede empezar con --dir=Terminal, que no es un paquete.
    if [[ "$grupo" == --dir=* ]]; then
        dir_actual="${grupo%% *}"
        dir_actual="${dir_actual#--dir=}"
        for p in $grupo; do
            [[ "$p" == --dir=* ]] && continue
            revisar "$dir_actual/$p"
        done
    else
        revisar "$grupo"
    fi
done

# Deduplicar (varios archivos pueden caer en el mismo directorio)
if [ ${#conflictos[@]} -gt 0 ]; then
    mapfile -t conflictos < <(printf '%s\n' "${conflictos[@]}" | sort -u)
fi
if [ ${#avisos[@]} -gt 0 ]; then
    mapfile -t avisos < <(printf '%s\n' "${avisos[@]}" | sort -u)
fi

if [ ${#avisos[@]} -gt 0 ]; then
    echo "ℹ️  Estas carpetas ya existen con archivos tuyos dentro:"
    printf '   %s\n' "${avisos[@]}"
    echo "   stow añadirá los symlinks del repo SIN borrar esos archivos."
    echo
fi

if [ ${#conflictos[@]} -gt 0 ]; then
    echo "❌ CONFLICTO: estos archivos ya existen y no son symlinks:"
    printf '   %s\n' "${conflictos[@]}"
    echo
    echo "   Si son tuyos, respáldalos antes. Por ejemplo:"
    printf '      mv "%s" "%s.bak"\n' "${conflictos[0]}" "${conflictos[0]}"
    echo "   Luego vuelve a correr ./install.sh."
    echo
    echo "   Abortando sin tocar nada."
    exit 1
fi

echo "🔗 Creando symlinks con stow..."
for grupo in "${STOW_GRUPOS[@]}"; do
    stow --target="$HOME" --verbose $grupo 2>&1 \
        | grep -E "^(stow:|WARNING:.*already exists)" | sed 's/^/   /' || true
done
echo "   Listo."

# --- 4. Aprovisionar el resto ------------------------------------------
echo
echo "🚀 Ejecutando execute.sh (puede pedir sudo y tardar)..."
"$REPO_DIR/execute.sh"

echo
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✅ Instalación completa."
echo
echo "Para revertir los symlinks que creó install.sh:"
for grupo in "${STOW_GRUPOS[@]}"; do
    echo "   stow -D --target=\"\$HOME\" $grupo"
done
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"