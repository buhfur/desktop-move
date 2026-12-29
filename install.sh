#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$(realpath -- "$0")")"
usage() {
    cat <<'EOF'
Usage: ./install.sh [--plan | --files-only | --verify-downloads] [--manager apt|dnf|pacman]
Default: install packages, restore the profile and pinned plugins, apply Plasma.
--plan              Print packages/actions without changing anything.
--files-only        Restore local configuration without network or sudo.
--verify-downloads  Download and verify ALL locked assets (both architectures).
Run as your normal desktop user. See README.md for scope and backups.
EOF
}
die() { printf 'desktop-move: %s\n' "$*" >&2; exit 1; }
mode=install
manager=
while (($#)); do
    case "$1" in
        --plan|--files-only|--verify-downloads) [[ $mode == install ]] || die "Choose one mode"; mode=${1#--};;
        --manager) shift; manager=${1:?missing package manager};;
        -h|--help) usage; exit 0;;
        *) die "Unknown argument: $1";;
    esac
    shift
done
if [[ -z $manager ]]; then
    for pair in apt:apt-get dnf:dnf pacman:pacman; do
        if command -v "${pair#*:}" >/dev/null; then manager=${pair%:*}; break; fi
    done
fi
common=(kitty alacritty tmux zsh fzf ripgrep ranger git curl tar gzip fontconfig
        plasma-desktop plasma-workspace dolphin sddm flatpak xdg-utils
        xclip wl-clipboard bat lsd nodejs npm make gcc)
case "$manager" in
    apt) packages=("${common[@]}" vim breeze python3 python3-pil libglib2.0-bin plasma-widgets-addons
                   plasma-nm breeze-icon-theme fonts-dejavu-core ca-certificates);;
    dnf) packages=("${common[@]}" vim-enhanced plasma-breeze python3 python3-pillow glib2 kdeplasma-addons plasma-nm
                   breeze-icon-theme dejavu-sans-fonts ca-certificates);;
    pacman) packages=("${common[@]}" vim breeze python python-pillow glib2 kdeplasma-addons plasma-nm
                      breeze-icons ttf-dejavu ca-certificates);;
    *) [[ -z $manager && $mode != install && $mode != plan ]] || die "Unsupported package manager: ${manager:-none}";;
esac
export PYTHONDONTWRITEBYTECODE=1
case "$mode" in
    plan) printf '%s native packages: %s\n' "$manager" "${packages[*]}"
          printf '%s\n' 'Pinned fonts, Neovim, Starship, editor/shell/tmux plugins, Sage Mist, KDE and Vesktop.'; exit;;
    verify-downloads) exec python3 tools/assets.py --verify-all;;
esac
((EUID != 0)) || die "Run as the destination user, not root."
[[ ${XDG_CONFIG_HOME:-$HOME/.config} == "$HOME/.config" &&
   ${XDG_DATA_HOME:-$HOME/.local/share} == "$HOME/.local/share" ]] ||
    die "This profile requires the standard XDG config and data directories."
if [[ $mode == files-only ]]; then exec python3 tools/restore.py; fi
case "$(uname -m)" in x86_64|aarch64|arm64) ;; *) die "No verified Neovim/Starship build for $(uname -m)";; esac
case "$manager" in
    apt) sudo apt-get update
         sudo apt-get -s install "${packages[@]}" >/dev/null
         sudo apt-get install -y "${packages[@]}";;
    dnf) sudo dnf --refresh install -y "${packages[@]}";;
    pacman) sudo pacman -Syu --needed --noconfirm "${packages[@]}";;
esac
export PATH="$HOME/.local/bin:$PATH"
python3 tools/restore.py
python3 tools/assets.py
python3 tools/plugins.py
fc-cache -f "$HOME/.local/share/fonts"
flatpak remote-add --user --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
flatpak remote-info --user flathub dev.vencord.Vesktop >/dev/null
flatpak install --user -y --noninteractive flathub dev.vencord.Vesktop
xdg-mime default dev.vencord.Vesktop.desktop x-scheme-handler/discord
xdg-mime default org.kde.dolphin.desktop inode/directory
zsh_path=$(command -v zsh)
if [[ $(getent passwd "$(id -un)" | cut -d: -f7) != "$zsh_path" ]]; then
    sudo usermod --shell "$zsh_path" "$(id -un)"
fi
if [[ -d /run/systemd/system && ! -e /etc/systemd/system/display-manager.service ]]; then
    sudo systemctl enable sddm.service
    sudo systemctl set-default graphical.target
fi
if [[ ${XDG_CURRENT_DESKTOP:-} == *KDE* && -n ${DBUS_SESSION_BUS_ADDRESS:-} ]]; then
    "$HOME/.local/bin/desktop-move-plasma" --apply
else
    echo 'Select Plasma at graphical login. The Sage desktop applies on first login.'
fi
echo 'Restore complete. Log out and back in for the login shell and session environment.'
