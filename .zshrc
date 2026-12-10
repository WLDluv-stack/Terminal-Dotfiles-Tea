# Este archivo es solo para zsh. Si se carga desde bash (por ejemplo con
# `source ~/.zshrc` estando en bash), no funciona: avisa y se detiene
# antes de soltar una pared de errores.
if [ -z "${ZSH_VERSION:-}" ]; then
    echo "Este archivo (.zshrc) es solo para zsh." >&2
    echo "Entra a zsh con: zsh" >&2
    echo "O hazlo tu shell por defecto con: chsh -s \$(which zsh)" >&2
    return 1 2>/dev/null || exit 1
fi

if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

export ZSH="$HOME/.oh-my-zsh"

ZSH_THEME="powerlevel10k/powerlevel10k"

plugins=(
    git
    zsh-autosuggestions
    zsh-syntax-highlighting
    zsh-history-substring-search
)

# Si Oh My Zsh no está instalado, avisar claro en vez de soltar
# "no existe el archivo" al cargar el .zshrc.
if [[ ! -f "$ZSH/oh-my-zsh.sh" ]]; then
    echo "Oh My Zsh no está instalado ($ZSH/oh-my-zsh.sh no existe)." >&2
    echo "Instálalo con: bash ~/dotfiles/install.sh" >&2
    return 1 2>/dev/null || exit 1
fi

source $ZSH/oh-my-zsh.sh

bindkey '^[[A' history-substring-search-up
bindkey '^[[B' history-substring-search-down

[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

export PATH="$HOME/.opencode/bin:$PATH"
