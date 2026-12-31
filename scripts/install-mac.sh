#!/usr/bin/env bash
# Set up a Mac: Homebrew packages (scripts/Brewfile), dotfiles (chezmoi),
# runtimes. Linux-only configs (i3, PipeWire, X11) are skipped
# by home/.chezmoiignore. Safe to re-run.
#
# Usage: scripts/install-mac.sh [options]
#   -y, --yes        don't ask before applying dotfiles
#   --no-packages    skip Homebrew, only set up dotfiles and plugins
#   --packages-only  only run brew bundle (what chezmoi runs by itself when
#                    the Brewfile changes)
#   -h, --help       show this help
set -euo pipefail
# shellcheck source=scripts/lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
parse_args "$@"

[ "$(uname -s)" = Darwin ] || die "This script is for macOS. On Arch use scripts/install.sh."
[ "$(id -u)" -ne 0 ] || die "Run as your normal user, not root."

load_brew() {
  if [ -x /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [ -x /usr/local/bin/brew ]; then
    eval "$(/usr/local/bin/brew shellenv)"
  fi
}

install_packages() {
  load_brew
  if ! command -v brew >/dev/null; then
    info "Installing Homebrew"
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    load_brew
  fi
  command -v brew >/dev/null || die "Homebrew isn't on PATH after installing."
  info "Installing packages from scripts/Brewfile"
  brew bundle --file="$REPO/scripts/Brewfile"
}

check_dev_tools() {
  # Informational only: Flutter desktop/iOS builds need Xcode, which comes
  # from the App Store (sign-in required) — there is nothing to script here.
  if ! command -v flutter >/dev/null 2>&1; then
    info "flutter isn't on PATH yet — open a new terminal; if it's still"
    info "missing: brew reinstall --cask flutter"
  fi
  if [ ! -d /Applications/Xcode.app ]; then
    info "Xcode is not installed; 'flutter run -d macos' and iOS builds need it:"
    info "  1. install Xcode from the App Store (or developer.apple.com/download)"
    info "  2. sudo xcode-select --switch /Applications/Xcode.app"
    info "  3. sudo xcodebuild -runFirstLaunch && sudo xcodebuild -license accept"
  fi
}

if [ "$PACKAGES_ONLY" = 1 ]; then
  install_packages
  exit 0
fi

info "Setting up macOS from $REPO"
if [ "$INSTALL_PACKAGES" = 1 ]; then install_packages; else load_brew; fi
apply_dotfiles
setup_runtimes
set_login_shell
check_dev_tools

echo
info "Done. Open a new terminal (kitty) to load the new shell."
echo "    Vim installs its coc extensions the first time it starts."
echo "    AeroSpace: open it once from /Applications and allow Accessibility access."
echo "    Later: edit configs as usual, then 'dots sync' to save and share them."
echo "    New app? 'dots scan' lists untracked configs, 'dots track' adds them."
