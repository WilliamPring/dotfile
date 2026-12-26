#!/usr/bin/env bash
# Set up an Arch Linux machine: packages, dotfiles (chezmoi), runtimes,
# login shell. Safe to re-run: each step skips what's done.
#
# Usage: scripts/install.sh [options]
#   -y, --yes        don't ask before applying dotfiles
#   --no-packages    skip pacman/AUR, only set up dotfiles and plugins
#   --packages-only  only install packages and enable services (what chezmoi
#                    runs by itself when a package list changes)
#   -h, --help       show this help
set -euo pipefail
# shellcheck source=scripts/lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
parse_args "$@"

[ "$(id -u)" -ne 0 ] || die "Run as your normal user; sudo is used where needed."
[ -f /etc/arch-release ] || die "This script is for Arch Linux. On macOS use scripts/install-mac.sh."

PKGLIST="$REPO/scripts/pkglist.txt"
AURLIST="$REPO/scripts/pkglist-aur.txt"

# Replace an installed package with one that conflicts with it, which
# `pacman --noconfirm` would refuse to do on its own.
swap_pkg() {
  local old=$1 new=$2
  if pacman -Qq "$old" >/dev/null 2>&1 && ! pacman -Qq "$new" >/dev/null 2>&1; then
    info "Replacing $old with $new"
    sudo pacman -Rdd --noconfirm "$old"
    sudo pacman -S --needed --noconfirm "$new"
  fi
}

install_packages() {
  if grep -qE '^(steam|lib32-)' < <(read_list "$PKGLIST") &&
     ! grep -q '^\[multilib\]' /etc/pacman.conf; then
    die "steam and lib32-* need the multilib repo. Uncomment [multilib] and the Include line under it in /etc/pacman.conf, then re-run."
  fi

  info "Updating the system"
  sudo pacman -Syu --needed --noconfirm base-devel git

  if ! command -v yay >/dev/null; then
    info "Installing yay (AUR helper)"
    local tmp
    tmp=$(mktemp -d)
    git clone --depth 1 https://aur.archlinux.org/yay-bin.git "$tmp/yay-bin"
    (cd "$tmp/yay-bin" && makepkg -si --noconfirm)
    rm -rf "$tmp"
  fi

  swap_pkg vim gvim
  swap_pkg rust rustup

  info "Installing packages from pkglist.txt"
  read_list "$PKGLIST" | sudo pacman -S --needed --noconfirm -

  info "Installing AUR packages from pkglist-aur.txt"
  local pkg
  for pkg in $(read_list "$AURLIST"); do
    yay -S --needed --noconfirm "$pkg" || warn "AUR package $pkg failed; skipping."
  done
}

install_wallpapers() {
  local src="$REPO/background/background"
  [ -d "$src" ] || return 0
  info "Copying wallpapers to /media/background"
  sudo mkdir -p /media/background
  sudo cp -n "$src"/* /media/background/
}

enable_services() {
  info "Enabling PipeWire user services"
  systemctl --user enable --now pipewire.socket pipewire-pulse.socket wireplumber.service \
    2>/dev/null || warn "PipeWire services will start after you log in again."

  # Login screen, unless another display manager is already set up.
  if [ ! -e /etc/systemd/system/display-manager.service ]; then
    info "Enabling LightDM (login screen)"
    sudo systemctl enable lightdm.service
  fi
  # NetworkManager, unless the network is already run by systemd-networkd or iwd
  # on its own (two network managers fight).
  if ! systemctl is-enabled --quiet NetworkManager.service 2>/dev/null &&
     ! systemctl is-enabled --quiet systemd-networkd.service 2>/dev/null &&
     ! systemctl is-enabled --quiet iwd.service 2>/dev/null; then
    info "Enabling NetworkManager"
    sudo systemctl enable NetworkManager.service
  fi
  # Re-applies the saved monitor profile after suspend (hotplug works without it).
  if ! systemctl is-enabled --quiet autorandr.service 2>/dev/null; then
    sudo systemctl enable autorandr.service 2>/dev/null || true
  fi
}

check_apptray() {
  if [ ! -x "$HOME/repos/apptray/apptray" ]; then
    warn "apptray isn't at ~/repos/apptray/apptray: Mod+d, Mod+Tab and Mod+Shift+d do nothing until it is."
  fi
}

if [ "$PACKAGES_ONLY" = 1 ]; then
  install_packages
  enable_services
  exit 0
fi

info "Setting up Arch from $REPO"
if [ "$INSTALL_PACKAGES" = 1 ]; then install_packages; fi
apply_dotfiles
install_wallpapers
setup_runtimes
set_login_shell
enable_services
check_apptray

echo
info "Done. Log out and back in (or reboot) to start i3 with the new setup."
echo "    Vim installs its coc extensions the first time it starts."
echo "    Later: edit configs as usual, then 'dots sync' to save and share them."
echo "    New app? 'dots scan' lists untracked configs, 'dots track' adds them."
