#!/usr/bin/env bash
#
# install.sh — Restaura los dotfiles creando symlinks hacia este directorio.
# Uso:  ./install.sh               (modo normal)
#       ./install.sh --dry-run     (solo muestra lo que haría; --dry también vale)
#       ./install.sh --sin-paquetes (no instala paquetes del sistema)
#
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DRY=false
NO_PKGS=false
for arg in "$@"; do
    case "$arg" in
        --dry|--dry-run) DRY=true ;;
        --sin-paquetes) NO_PKGS=true ;;
        *) echo "Uso: $0 [--dry-run] [--sin-paquetes]" >&2; exit 1 ;;
    esac
done

LOG_OK=()
BACKUP_DIR="$HOME/.local/share/dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
BACKED_UP=0

# Enlaza $1 (origen en el repo) a $2 (destino en $HOME), respaldando lo que
# ya exista en una carpeta con fecha y hora. Lo que ya está enlazado al repo
# no se toca.
link() {
    local src="$1" dest="$2"
    if [[ -L "$dest" && "$(readlink -f "$dest")" == "$src" ]]; then
        echo "  ya enlazado: $dest"
        return
    fi
    if [[ -e "$dest" || -L "$dest" ]]; then
        if [[ "$DRY" == true ]]; then
            echo "  [dry] respaldo: $dest -> $BACKUP_DIR"
        else
            local rel="${dest#$HOME/}"
            mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
            mv "$dest" "$BACKUP_DIR/$rel"
            echo "  respaldo: $dest -> $BACKUP_DIR/$rel"
        fi
        BACKED_UP=$((BACKED_UP + 1))
    fi
    if [[ "$DRY" == true ]]; then
        echo "  [dry] enlazar $src -> $dest"
    else
        mkdir -p "$(dirname "$dest")"
        ln -s "$src" "$dest"
    fi
    LOG_OK+=("$dest")
}

# Gestor de paquetes según la distro (vacío si no se reconoce).
detect_pm() {
    local id="" like=""
    if [[ -f /etc/os-release ]]; then
        id="$(grep -m1 '^ID=' /etc/os-release | cut -d= -f2- | tr -d '"')"
        like="$(grep -m1 '^ID_LIKE=' /etc/os-release 2>/dev/null | cut -d= -f2- | tr -d '"' || true)"
    fi
    case "$id" in
        void) echo xbps; return ;;
        debian|ubuntu|linuxmint|pop|zorin|elementary) echo apt; return ;;
        arch|cachyos|manjaro|endeavouros|garuda) echo pacman; return ;;
    esac
    case "$like" in
        *debian*|*ubuntu*) echo apt; return ;;
        *arch*) echo pacman; return ;;
    esac
    echo ""
}

echo "Dotfiles: $DOTFILES_DIR"
echo "Home:     $HOME"
echo

# --- Paquetes del sistema según la distro ----------------------------------
PKGS="zsh git curl kitty neovim btop cmus"
PM=""
if [[ "$NO_PKGS" == false ]]; then
    PM="$(detect_pm)"
    if [[ -z "$PM" ]]; then
        echo "Distro no reconocida: no se instalarán paquetes."
        echo "Instala a mano: zsh git curl kitty neovim btop cmus fastfetch"
    else
        SUDO=""
        if [[ "$(id -u)" -ne 0 ]]; then
            if command -v sudo >/dev/null 2>&1; then
                SUDO="sudo"
            else
                echo "aviso: no hay sudo y no eres root; no se instalarán paquetes."
                PM=""
            fi
        fi
    fi
fi
if [[ -n "$PM" ]]; then
    if [[ "$DRY" == true ]]; then
        echo "Se instalarían con $PM: $PKGS (y fastfetch si está disponible)."
    else
        echo "== Paquetes ($PM) =="
        case "$PM" in
            xbps)
                $SUDO xbps-install -Syu || echo "aviso: no se pudo actualizar el sistema."
                $SUDO xbps-install -y $PKGS || echo "aviso: no se pudieron instalar todos los paquetes."
                $SUDO xbps-install -y fastfetch 2>/dev/null || echo "aviso: fastfetch no está disponible; instálalo a mano si lo quieres."
                ;;
            apt)
                $SUDO apt update || echo "aviso: no se pudo actualizar la lista de paquetes."
                $SUDO apt install -y $PKGS || echo "aviso: no se pudieron instalar todos los paquetes."
                $SUDO apt install -y fastfetch 2>/dev/null || echo "aviso: fastfetch no está disponible en esta distro; instálalo a mano si lo quieres."
                ;;
            pacman)
                $SUDO pacman -Sy --noconfirm $PKGS || echo "aviso: no se pudieron instalar todos los paquetes."
                $SUDO pacman -Sy --noconfirm fastfetch 2>/dev/null || echo "aviso: fastfetch no está disponible; instálalo a mano si lo quieres."
                ;;
        esac
    fi
fi

# --- Oh My Zsh y Powerlevel10k (se instalan si faltan) ----------------------
if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
    if [[ "$DRY" == true ]]; then
        echo "Se instalaría Oh My Zsh (el tema Powerlevel10k y los plugins vienen en el repo)."
    else
        for cmd in curl git; do
            if ! command -v "$cmd" >/dev/null 2>&1; then
                echo "Error: falta $cmd, necesario para instalar Oh My Zsh." >&2
                exit 1
            fi
        done
        echo "Instalando Oh My Zsh..."
        KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
    fi
fi

# --- Archivos individuales del HOME ---------------------------------------
echo "== Archivos raiz =="
for name in .bash_logout .bashrc .fonts.conf .p10k.zsh .profile .zshrc; do
    link "$DOTFILES_DIR/$name" "$HOME/$name"
done

# --- .oh-my-zsh/custom (plugins y temas) ----------------------------------
echo "== Oh My Zsh custom =="
link "$DOTFILES_DIR/.oh-my-zsh/custom" "$HOME/.oh-my-zsh/custom"

# --- Neovim (config en ~/.config/nvim) ------------------------------------
echo "== Neovim =="
link "$DOTFILES_DIR/.config/nvim" "$HOME/.config/nvim"

# --- Base de LazyVim en ~/.local/share/nvim/lazy --------------------------
echo "== LazyVim =="
link "$DOTFILES_DIR/nvim-lazy" "$HOME/.local/share/nvim/lazy"

# --- Fuentes (0xProto Nerd Font, incluida en el repo) -----------------------
echo "== Fuentes =="
link "$DOTFILES_DIR/.local/share/fonts" "$HOME/.local/share/fonts"

# --- Configuraciones en ~/.config ------------------------------------------
echo "== .config =="
while IFS= read -r d; do
    name="$(basename "$d")"
    [[ "$name" == "nvim" ]] && continue
    link "$DOTFILES_DIR/.config/$name" "$HOME/.config/$name"
done < <(find "$DOTFILES_DIR/.config" -maxdepth 1 -mindepth 1 | sort)

# --- Caché de fuentes -------------------------------------------------------
if [[ "$DRY" == true ]]; then
    echo "Se reconstruiría la caché de fuentes."
elif command -v fc-cache >/dev/null 2>&1; then
    fc-cache -f "$HOME/.local/share/fonts" >/dev/null 2>&1 || true
fi

echo
if [[ "$BACKED_UP" -gt 0 ]]; then
    if [[ "$DRY" == true ]]; then
        echo "Se respaldarían $BACKED_UP archivos en: $BACKUP_DIR"
    else
        echo "Respaldo creado en: $BACKUP_DIR ($BACKED_UP archivos)"
    fi
else
    echo "No había configuraciones previas que respaldar."
fi
echo
echo "Completado:"
printf '  - %s\n' "${LOG_OK[@]}"
echo
if [[ "$DRY" == true ]]; then
    echo "Fin del modo de prueba."
else
    echo "Recarga la configuracion con: source ~/.zshrc"
fi
