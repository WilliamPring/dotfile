# shellcheck shell=bash
# shellcheck disable=SC2034  # INSTALL_PACKAGES etc. are read by the calling scripts
# Shared by scripts/install.sh (Arch) and scripts/install-mac.sh.
# Sourced, not run. Written for bash 3.2 (macOS's /bin/bash): no mapfile,
# no associative arrays.

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

RED=$'\033[0;31m'; GREEN=$'\033[0;32m'; YELLOW=$'\033[1;33m'; NC=$'\033[0m'
info() { printf '%s[+]%s %s\n' "$GREEN" "$NC" "$*"; }
warn() { printf '%s[!]%s %s\n' "$YELLOW" "$NC" "$*" >&2; }
die()  { printf '%s[x]%s %s\n' "$RED" "$NC" "$*" >&2; exit 1; }

# Set by parse_args; INSTALL_PACKAGES is read by the calling script.
ASSUME_YES=0
INSTALL_PACKAGES=1
PACKAGES_ONLY=0

# Print the comment block at the top of the calling script, minus the shebang.
usage() { sed -n '2,/^[^#]/{/^#/s/^# \{0,1\}//p;}' "$0"; }

parse_args() {
  local arg
  for arg in "$@"; do
    case "$arg" in
      -y|--yes)      ASSUME_YES=1 ;;
      --no-packages) INSTALL_PACKAGES=0 ;;
      --packages-only) PACKAGES_ONLY=1 ;;
      -h|--help)     usage; exit 0 ;;
      *)             die "Unknown option: $arg (try --help)" ;;
    esac
  done
}

confirm() { # confirm "Question?"  -> 0 for yes
  [ "$ASSUME_YES" = 1 ] && return 0
  local answer
  read -r -p "$1 [y/N] " answer
  case "$answer" in [yY]*) return 0 ;; *) return 1 ;; esac
}

# A package list without comments or blank lines, one name per line.
read_list() {
  sed -e 's/#.*//' -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//' -e '/^$/d' "$1"
}

# Point chezmoi at this repo, back up every file it would change, then apply.
apply_dotfiles() {
  command -v chezmoi >/dev/null || die "chezmoi isn't installed (it's in the package lists)."

  # Pre-fill chezmoi's per-machine questions from an existing git identity.
  # The keys are the prompt texts in home/.chezmoi.toml.tmpl.
  local name email
  name=$(git config --global user.name 2>/dev/null || true)
  email=$(git config --global user.email 2>/dev/null || true)
  local args=(init --source "$REPO")
  [ -n "$name" ]  && args+=(--promptString "Git name (user.name)=$name")
  [ -n "$email" ] && args+=(--promptString "Git email for this machine (user.email)=$email")
  info "Configuring chezmoi to use $REPO"
  chezmoi "${args[@]}"

  local changes
  changes=$(chezmoi status) || die "chezmoi status failed"
  if [ -z "$changes" ]; then
    info "Dotfiles already match the repo."
    return 0
  fi

  echo "Files chezmoi will write (A = add, M = modify, R = run):"
  echo "$changes"

  # Keep a copy of every existing file that's about to be replaced.
  local backup line path
  backup="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
  while IFS= read -r line; do
    path=${line:3}
    if [ -f "$HOME/$path" ] || [ -L "$HOME/$path" ]; then
      mkdir -p "$backup/$(dirname "$path")"
      cp -P "$HOME/$path" "$backup/$path"
    fi
  done <<<"$changes"
  [ -d "$backup" ] && info "Existing versions backed up to $backup"

  if confirm "Apply these changes to your home directory?"; then
    # This script installs packages itself (or was told not to), so chezmoi's
    # install-packages hook only records the package lists as done.
    DOTFILES_SKIP_PACKAGE_HOOK=1 chezmoi apply --force
    info "Dotfiles applied."
  else
    warn "Skipped. Review with 'chezmoi diff', then run 'chezmoi apply'."
  fi
}

# Runtimes from ~/.config/mise/config.toml, plus a default Rust toolchain.
setup_runtimes() {
  if command -v mise >/dev/null; then
    info "Installing runtimes with mise (node, pnpm)"
    mise install || warn "mise install failed; run 'mise install' later."
  fi
  if command -v rustup >/dev/null && ! rustup default >/dev/null 2>&1; then
    info "Setting the default Rust toolchain to stable"
    rustup default stable || warn "rustup default stable failed."
  fi
}

set_login_shell() {
  local zsh_path
  zsh_path=$(command -v zsh) || { warn "zsh not found"; return 0; }
  [ "${SHELL:-}" = "$zsh_path" ] && return 0
  if ! grep -qx "$zsh_path" /etc/shells; then
    warn "$zsh_path isn't in /etc/shells; not changing the login shell."
    return 0
  fi
  info "Setting login shell to $zsh_path"
  chsh -s "$zsh_path" || warn "chsh failed; run: chsh -s $zsh_path"
}
