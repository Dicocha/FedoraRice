# --- ENTORNO Y PATH ---
export ZSH="$HOME/.oh-my-zsh"

# --- CONFIGURACIÓN DE PLUGINS ---
# Nota: git viene preinstalado con OMZ. 
# Los otros dos los clonaremos en el paso de automatización abajo.
plugins=(
    git
    zsh-autosuggestions
    zsh-syntax-highlighting
)

# Cargar Oh My Zsh
source $ZSH/oh-my-zsh.sh

# --- PROMPT (STARSHIP) ---
# Inicializa el prompt personalizado que configuramos en la sesión anterior
eval "$(starship init zsh)"

# --- AUTOMATIZACIÓN DE TERMINAL (TMUX & FASTFETCH) ---
# Explicación del bloque:
# 1. Verifica si tmux está instalado (command -v)
# 2. Verifica que NO estemos ya dentro de una sesión de tmux (-z "$TMUX")
# 3. Verifica que no estemos en una TTY pura o entorno que rompa tmux
if command -v tmux &> /dev/null && [ -z "$TMUX" ] && [ "$TERM" != "linux" ]; then
    # Intenta acoplarse a la sesión llamada 'default', si no existe, crea una nueva.
    tmux attach-session -t default 2>/dev/null || tmux new-session -s default
fi

# Ejecuta fastfetch al abrir la terminal (fuera de tmux o al iniciar la shell)
if [ -z "$TMUX" ]; then
    fastfetch
fi

# opencode
export PATH="$HOME/.opencode/bin:$PATH"
