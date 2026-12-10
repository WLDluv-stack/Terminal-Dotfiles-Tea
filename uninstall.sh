#!/usr/bin/env bash
# Desinstala los dotfiles: quita los symlinks hacia este repo y restaura
# el respaldo más reciente de ~/.local/share/dotfiles-backup/ (se conserva).
# No desinstala paquetes ni Oh My Zsh.
# Uso: ./uninstall.sh [--si]
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIRM=true
[[ "${1:-}" == "--si" ]] && CONFIRM=false

if [[ "$CONFIRM" == true ]]; then
    read -r -p "Quitar los enlaces de los dotfiles y restaurar el respaldo más reciente? [s/N] " ans || ans=""
    if [[ ! "$ans" =~ ^[sS]$ ]]; then
        echo "Cancelado."
        exit 0
    fi
fi

# Quita cada symlink que apunte dentro del repo.
remove_link() {
    local dest="$1"
    if [[ -L "$dest" && "$(readlink -f "$dest")" == "$DOTFILES_DIR"* ]]; then
        rm "$dest"
        echo "  quitado: $dest"
    fi
}

for name in .bash_logout .bashrc .fonts.conf .p10k.zsh .profile .zshrc; do
    remove_link "$HOME/$name"
done
remove_link "$HOME/.oh-my-zsh/custom"
remove_link "$HOME/.config/nvim"
remove_link "$HOME/.local/share/nvim/lazy"
remove_link "$HOME/.local/share/fonts"
while IFS= read -r d; do
    remove_link "$HOME/.config/$(basename "$d")"
done < <(find "$DOTFILES_DIR/.config" -maxdepth 1 -mindepth 1 | sort)

# Restaura el respaldo más reciente (se conserva).
LATEST="$(ls -d "$HOME/.local/share/dotfiles-backup/"*/ 2>/dev/null | sort | tail -n 1)" || true
if [[ -n "${LATEST:-}" ]]; then
    cp -a "$LATEST"/. "$HOME"/
    echo "Respaldo restaurado desde: $LATEST (se conserva)"
else
    echo "No hay respaldo que restaurar."
fi
echo "Listo. Los paquetes y Oh My Zsh no se desinstalan, y la shell por defecto no se cambia (si es zsh, sigue siéndolo)."
