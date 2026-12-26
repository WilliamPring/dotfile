# Dotfiles Repo

Dotfiles for an Arch Linux i3 desktop and a Mac, managed with
[chezmoi](https://www.chezmoi.io). One repo; each machine gets the shared files
plus its own OS-specific ones.

## Layout

```
.chezmoiroot               → "home": chezmoi's source state is home/, not the repo root
home/                      → everything chezmoi writes into ~
  dot_zshrc, dot_zprofile, dot_zsh_plugins.txt, dot_vimrc, dot_tmux.conf, ...
  dot_config/              → ~/.config/
  .chezmoi.toml.tmpl       → per-machine questions (git name/email), asked by `chezmoi init`
  .chezmoiignore           → which files each OS skips (Linux desktop vs macOS)
  .chezmoiexternal.toml    → git repos chezmoi clones: antidote, TPM + tmux plugins, ALE, coc.nvim
background/background/     → wallpapers, copied to /media/background by install.sh
scripts/install.sh         → Arch: packages + dotfiles + runtimes + shell
scripts/install-mac.sh     → macOS: Homebrew + dotfiles + runtimes
scripts/lib.sh             → helpers shared by both install scripts
scripts/pkglist.txt        → official Arch packages (one per line, # comments)
scripts/pkglist-aur.txt    → AUR packages
scripts/Brewfile           → macOS packages
```

chezmoi naming: `dot_` becomes a leading `.`, `executable_` sets +x, and a
`.tmpl` suffix means the file is a Go template (only `dot_config/git/config.tmpl`
and the `.chezmoi*` files are templates).

## Key Config Files

| Source file | Deploys to | Purpose |
|------|------|---------|
| `home/dot_zshrc` | `~/.zshrc` | Zsh: antidote plugins, vi mode, fzf (fd/bat previews) + fzf-tab, mise, zoxide, Starship |
| `home/dot_zsh_plugins.txt` | `~/.zsh_plugins.txt` | antidote plugin list (order matters) |
| `home/dot_zprofile` | `~/.zprofile` | Homebrew shellenv + mise shims for login shells |
| `home/dot_vimrc` | `~/.vimrc` | Vim: 4-space default, ALE (lint/fix) + coc.nvim (LSP) |
| `home/dot_tmux.conf` | `~/.tmux.conf` | tmux: prefix Ctrl-a, vim keys, TPM, resurrect/continuum |
| `home/dot_xprofile` | `~/.xprofile` | X login: PATH (incl. mise shims) + monitors (autorandr profile, else fixed xrandr) |
| `home/dot_xinitrc` | `~/.xinitrc` | startx: sources .xprofile, launches i3 |
| `home/dot_Xresources` | `~/.Xresources` | urxvt config |
| `home/dot_config/i3/` | `~/.config/i3/` | Modular i3 config via `config.d/` (bind, startup, bar, color) |
| `home/dot_config/git/config.tmpl` | `~/.config/git/config` | Shared git settings; identity from chezmoi data |
| `home/dot_config/mise/config.toml` | `~/.config/mise/config.toml` | Global node/pnpm versions (replaces nvm) |
| `home/dot_config/aerospace/` | `~/.config/aerospace/` | macOS tiling WM, keys mirror i3 |
| `home/dot_config/kitty/` | `~/.config/kitty/` | Kitty terminal |
| `home/dot_config/vim/coc-settings.json` | `~/.config/vim/` | coc.nvim settings |
| `home/dot_local/bin/executable_dots` | `~/.local/bin/dots` | Track/sync helper (scan, track, add, sync) |
| `home/dot_local/bin/executable_nightlight` | `~/.local/bin/nightlight` | gammastep on/off/status (Linux): i3 `$mod+n`, bar block, apptray |
| `home/dot_config/apptray/apptray.conf` | `~/.config/apptray/apptray.conf` | apptray theme, keys, `[actions]` quick settings (Linux) |

Linux desktop extras under `home/dot_config/`: picom (compositor, vsync only),
gammastep (clock-based colour temperature; `nightlight` toggles it), flameshot
(screenshots; i3 `Print`). All three start from `i3/config.d/startup.conf` or
binds. The night light bar block redraws on SIGRTMIN+4 (`signal = 4` in
i3status-rust, `BAR_SIGNAL` in `nightlight`): keep the two in step.

Also under `home/dot_config/`: i3status-rust, i3-resurrect, starship.toml, mpv,
newsboat, easyeffects, patchbay, jack_mixer, keyboard (Via layouts), htop,
autostart, systemd.

## Workflow

`dots` (`home/dot_local/bin/executable_dots` → `~/.local/bin/dots`) wraps
chezmoi + git; README.md documents it for the user.

### Changing a dotfile

Edit the live file, then `dots sync` (chezmoi re-add → git commit → pull
--rebase → chezmoi apply → push). Or edit in the repo and `chezmoi apply`.
`~/.config/git/config` is a template: edit `home/dot_config/git/config.tmpl`.

### Tracking a new file

```bash
dots scan                    # untracked configs: safe vs needs a look
dots track                   # pick which to track (OS-only goes into .chezmoiignore)
dots add [--linux|--mac] ~/.config/foo
```

`home/.chezmoiignore` has the OS lists (new entries are inserted above the
`# end of Linux-only list` / `# end of macOS-only list` markers, which `dots`
depends on) and an unconditional never-track list (tokens, browser profiles,
caches). `[add] secrets = "error"` in `.chezmoi.toml.tmpl` makes chezmoi refuse
files that look like they hold secrets. chezmoi runs in its default copy mode,
not symlink mode: symlink mode loses edits from apps that save by replacing the
file (tested).

### Fresh machine

```bash
git clone <this repo> ~/repos/dotfile
~/repos/dotfile/scripts/install.sh        # Arch
~/repos/dotfile/scripts/install-mac.sh    # macOS
```

Both scripts are safe to re-run. They install packages, point chezmoi at the
clone, show what will change, back up any file that would be overwritten to
`~/.dotfiles-backup/<timestamp>/`, then apply. Flags: `--yes`, `--no-packages`.

### Packages

- Arch: add to `scripts/pkglist.txt` (official) or `scripts/pkglist-aur.txt`.
- macOS: add to `scripts/Brewfile`.
- `home/.chezmoiscripts/run_onchange_after_install-packages.sh.tmpl` embeds a
  hash of each list, so chezmoi re-runs `install.sh --packages-only` /
  `install-mac.sh --packages-only` on `chezmoi apply` whenever a list changes.
  The install scripts set `DOTFILES_SKIP_PACKAGE_HOOK=1` around their own apply
  (they install packages themselves).
- `topgrade` updates everything.

## System Stack

- **WM**: i3 + i3status-rust (Linux), AeroSpace (macOS)
- **Launcher**: apptray (`~/repos/apptray`, separate repo)
- **Shell**: zsh + antidote + Starship, vi mode
- **Runtimes**: mise (node LTS + pnpm; honours `.nvmrc`)
- **Terminal**: kitty (urxvt config kept in .Xresources)
- **Editor**: Vim (gvim package on Arch, for +clipboard)
- **Audio**: PipeWire + EasyEffects + Jack
- **Distro**: Arch Linux (pacman + yay), macOS (Homebrew)
- **Security**: Mullvad VPN, Bitwarden, KeePassXC
- **Virt**: libvirt/QEMU + virt-manager

## User Preferences

- Vim-style keybindings everywhere (i3, tmux, shell, AeroSpace)
- i3 Mod key = Alt; AeroSpace uses Alt too
- Monitors: DisplayPort-2 primary (144 Hz), DisplayPort-1 left, DisplayPort-0 right
