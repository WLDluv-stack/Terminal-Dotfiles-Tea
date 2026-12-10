# 🐚 Dotfiles

![Linux](https://img.shields.io/badge/Linux-FCC624?style=flat&logo=linux&logoColor=black)
![Zsh](https://img.shields.io/badge/Zsh-1A2B34?style=flat&logo=gnu-bash&logoColor=white)
![Neovim](https://img.shields.io/badge/Neovim-57A143?style=flat&logo=neovim&logoColor=white)
![Kitty](https://img.shields.io/badge/Kitty-000000?style=flat&logo=kitty&logoColor=white)
![Catppuccin](https://img.shields.io/badge/Catppuccin%20Mocha-CDD6F4?style=flat&logo=catppuccin&logoColor=black)
![License: GPL-3.0](https://img.shields.io/badge/License-GPL--3.0-a6e3a1?style=flat)

Configuración de terminal de `wld` para Linux: **zsh + Powerlevel10k + Oh My Zsh**, terminal **Kitty** con tema Catppuccin Mocha, **Neovim** con LazyVim, y herramientas como fastfetch, btop y cmus.

## 📸 Capturas

![Kitty con fastfetch](assets/terminal-fastfetch.jpg)

## 🚀 Instalación rápida

En una máquina nueva, solo son tres pasos:

```bash
git clone https://github.com/WLDluv-stack/cajeta-dotfiles.git ~/dotfiles
cd ~/dotfiles
bash install.sh
```

Al final, el instalador pregunta si quieres que **zsh sea tu shell por defecto** (con `chsh`). Si dices que sí, cierra y vuelve a abrir la terminal para que tome efecto. Si dices que no, entra a zsh y recarga ahí:

```bash
zsh
source ~/.zshrc
```

> El `.zshrc` es solo para zsh: no lo cargues con `source ~/.zshrc` estando en bash, porque la sintaxis de zsh no funciona ahí. Si lo haces por error, el propio `.zshrc` te avisa y se detiene en lugar de soltar errores.

> El instalador crea *symlinks* hacia el repositorio. Si el destino ya existe, lo respalda en una carpeta con fecha y hora en `~/.local/share/dotfiles-backup/`. Puedes previsualizar los cambios sin tocar nada con `bash install.sh --dry-run`. El archivo no tiene permiso de ejecución en el repo, por eso se corre con `bash install.sh`.

## 📦 Qué incluye

| Ruta | Descripción |
| ---- | ----------- |
| `.zshrc` | Configuración principal de zsh |
| `.p10k.zsh` | Tema Powerlevel10k (prompt) |
| `.bashrc`, `.profile`, `.bash_logout` | Config de bash |
| `.fonts.conf` | Config de fuentes (fontconfig) |
| `.local/share/fonts/` | Fuente 0xProto Nerd Font (incluida en el repo) |
| `.oh-my-zsh/custom/` | Plugins (autosuggestions, syntax-highlighting, history-substring-search) y tema p10k |
| `.config/kitty/` | Terminal Kitty (kitty.conf + tema Catppuccin Mocha) |
| `.config/nvim/` | Neovim basado en LazyVim (init.lua, lua/config, lua/plugins) |
| `nvim-lazy/` | Base de LazyVim y lazy.nvim (se regenera automáticamente) |
| `.config/fastfetch/` | Banner de sistema |
| `.config/btop/` | Temas de btop |
| `.config/cmus/` | Biblioteca y playlists de cmus |
| `.config/konsolerc` | Konsole (KDE) |
| `.config/opencode/` | Config del CLI opencode |
| `install.sh` | Instalador: paquetes según la distro, Oh My Zsh y symlinks |
| `uninstall.sh` | Desinstalador: quita los enlaces y restaura el respaldo más reciente |
| `LICENSE` | Licencia GPL-3.0 |

## ✅ Requisitos

- **git**, para clonar el repo.
- **sudo**, para instalar los paquetes del sistema.
- Conexión a internet (paquetes, Oh My Zsh y la fuente).

El instalador detecta la distro — Void (xbps), Debian/Ubuntu y derivadas como Mint, Kali o MX (apt), Arch y derivadas como Artix, CachyOS o Manjaro (pacman), Fedora y RHEL/Alma/Rocky (dnf, con EPEL), openSUSE (zypper), Alpine (apk) y Gentoo (emerge) — e instala **zsh, git, curl, kitty, neovim, btop y cmus** con su gestor de paquetes, además de **Oh My Zsh** y el tema **Powerlevel10k** si faltan. Neovim debe ser >= 0.9 para LazyVim. `fastfetch` se instala si está disponible en la distro (en Debian/Ubuntu viejos no está en los repositorios y hay que instalarlo a mano). Con `bash install.sh --sin-paquetes` se salta la instalación de paquetes.

## 🔧 Cómo funciona `install.sh`

1. Instala los paquetes del sistema según la distro (Void: xbps, Debian/Ubuntu y derivadas: apt, Arch y derivadas incl. Artix: pacman, Fedora/RHEL: dnf, openSUSE: zypper, Alpine: apk, Gentoo: emerge).
2. Instala Oh My Zsh si falta (con `KEEP_ZSHRC=yes`, sin tocar tu `.zshrc`); el tema Powerlevel10k y los plugins ya vienen en el repo.
3. Enlaza cada archivo y carpeta con symlinks hacia el repositorio, así que editar un archivo en `~/dotfiles` actualiza tu configuración al instante. Lo que enlaza:

1. Archivos raíz del home: `.bash_logout`, `.bashrc`, `.fonts.conf`, `.p10k.zsh`, `.profile`, `.zshrc`
2. `.oh-my-zsh/custom` (plugins y temas)
3. `.config/nvim` y la base de LazyVim en `~/.local/share/nvim/lazy`
4. `.local/share/fonts` (0xProto Nerd Font)
5. Todo lo que haya en `.config/` (kitty, btop, cmus, fastfetch, opencode, konsolerc)

Al final reconstruye la caché de fuentes para que la 0xProto se vea desde el primer inicio. Si ya tienes configuraciones en `$HOME`, primero las mueve a un respaldo con fecha y hora en `~/.local/share/dotfiles-backup/`; lo que ya está enlazado no se toca, y correr el instalador dos veces no crea respaldos vacíos.

## 🗑️ Desinstalación

```bash
bash uninstall.sh
```

Quita los enlaces hacia el repo y restaura el respaldo más reciente de `~/.local/share/dotfiles-backup/` (el respaldo se conserva). Pide confirmación; usa `bash uninstall.sh --si` para saltarla. No desinstala paquetes ni Oh My Zsh, ni cambia la shell por defecto (si es zsh, sigue siéndolo).

## 📝 Notas

- Los repositorios `.git` de los plugins quedan excluidos de esta copia.
- `nvim-lazy/` es la base de LazyVim que lazy.nvim gestiona; puede volver a clonarse/regenerarse automáticamente desde `lazy-lock.json`.
- Los historiales (`*.history`) y cachés se excluyen.
- La fuente 0xProto Nerd Font viene incluida en `.local/share/fonts/`; Kitty la usa tal cual (`font_family 0xProto Nerd Font`).
- Los respaldos viejos `.bak` de versiones anteriores del instalador quedan donde estaban; el sistema actual usa carpetas con fecha y hora.

## Licencia

GPL-3.0. Ver [LICENSE](LICENSE).

