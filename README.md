# Dotfiles

Dotfiles for an Arch Linux i3 desktop and a Mac, managed with
[chezmoi](https://www.chezmoi.io). Shared files (zsh, Vim, tmux, git, kitty,
Starship, mise) go to both machines; i3, PipeWire and X11 configs only go to
Linux, and AeroSpace only to macOS.

| Layer | Arch | macOS |
|-------|------|-------|
| Window manager | i3 + i3status-rust | AeroSpace (same Alt+hjkl keys) |
| Launcher | apptray (`~/repos/apptray`) | Spotlight / apptray |
| Shell | zsh + antidote + Starship, vi mode | same |
| Runtimes | mise (node LTS, pnpm; honours `.nvmrc`) | same |
| Terminal | kitty | kitty |
| Editor | Vim (gvim package) + ALE + coc.nvim | Vim (Homebrew) + ALE + coc.nvim |
| Files | yazi | yazi |
| Audio | PipeWire + EasyEffects + Jack | — |
| Packages | `scripts/pkglist.txt`, `pkglist-aur.txt` | `scripts/Brewfile` |

## Set up a machine

```bash
git clone <this repo> ~/repos/dotfile
cd ~/repos/dotfile
scripts/install.sh        # Arch
scripts/install-mac.sh    # macOS
```

Both scripts are safe to re-run, and both:

1. Install packages. On Arch it stops with instructions if `[multilib]` is
   off in `/etc/pacman.conf`, since `steam` and `lib32-*` need it.
2. Point chezmoi at this clone and ask for your git name and email once
   (pre-filled from an existing `git config --global`).
3. List every file that will change, copy the current versions to
   `~/.dotfiles-backup/<timestamp>/`, ask, then apply.
4. `chezmoi apply` also clones antidote, TPM and the tmux plugins, ALE and coc.nvim.
5. Install node and pnpm with mise, and set zsh as the login shell.

Arch also copies wallpapers to `/media/background` and enables the PipeWire
user services.

### Flutter projects (e.g. yomari)

On macOS the Brewfile installs the Flutter SDK and CocoaPods; Xcode itself
comes from the App Store and `scripts/install-mac.sh` warns if it is missing.
On Arch the yomari repo vendors its own SDK in `.flutter/` (gitignored), so a
fresh machine needs that download once.

Options: `--yes` (don't ask), `--no-packages` (dotfiles only), `--help`.

Vim installs its coc extensions (tsserver, json, pyright, go) the first time
it starts.

## Day to day: the `dots` command

`dots` (installed to `~/.local/bin/dots`) wraps chezmoi and git so you rarely
need either directly. Run it from any folder.

```bash
dots status          # what you changed, what's not pushed, what's untracked
dots sync            # save edits → commit → pull the other machine's → apply → push
dots edit ~/.zshrc   # edit the repo copy in $EDITOR, then apply it to ~
dots scan            # list configs in ~/.config that aren't tracked yet
dots track           # go through them and pick which to track
dots add ~/.config/x # track one thing (any path in ~)
dots forget ~/.config/x   # stop tracking (the file in ~ stays)
dots diff            # what applying the repo would change in ~
dots cd              # shell in the repo
```

### Editing a config

Edit the real file as usual (`vim ~/.zshrc`, or let the app save its settings),
then run `dots sync`. That copies your edits into the repo, commits, pulls
anything new from the other machine, applies it, and pushes. Run `dots sync` on
the other machine to get the change.

If the sync would add files that are new to the repo, `dots sync` lists them
and asks first (the repo is public). Answer no and they're left out of the
commit; `dots sync -y` skips the question. Edits to files already tracked
never ask.

Don't edit `~/.config/git/config` directly: it's generated from
`home/dot_config/git/config.tmpl`. Use `dots edit ~/.config/git/config`, or
put machine-only settings in `~/.config/git/config.local`.

### Tracking a new app

```bash
dots scan
```

```
Looks safe to track (3):
  .config/lazygit                          1 files, 4 KB
  .config/yazi                             2 files, 8 KB
  .config/yazi/keymap.toml                 4 KB          ← new file in a tracked folder
Needs a look first (1):
  .config/foo                              may hold a secret: .config/foo/auth.conf
```

Then `dots track` asks about each safe one:

- **Both machines**: the default for cross-platform apps (yazi, lazygit, btop,
  kitty, starship, nvim...) and files straight in `~` (`.inputrc`, `.bashrc`).
- **This OS only**: the default for everything else, so a Linux desktop app's
  config never lands on the Mac. It adds the path to the OS list in
  `home/.chezmoiignore`.

`dots track --all` takes the defaults without asking. Then `dots sync`.

For one path: `dots add ~/.config/x` (both machines), or
`dots add --linux` / `--mac` / `--this-os ~/.config/x`.

### What never gets tracked

- The **never-track list** at the bottom of `home/.chezmoiignore`: logins and
  tokens (`gh`, Bitwarden, Mullvad, gcloud...), browser and chat profiles,
  caches, `*.db`, `*.log`. `dots scan` never suggests these and chezmoi refuses
  to add them. Add a line for anything else that should stay local.
- **Secrets**: chezmoi scans every file it adds and refuses ones that look like
  a password, token or private key (`[add] secrets = "error"`). `dots scan` also
  flags large folders, binary files and anything that looks like a secret under
  "Needs a look first".

### Under the hood

`dots` uses plain chezmoi, so these all still work:

```bash
chezmoi diff / apply      # preview / write repo → ~
chezmoi re-add            # copy edits in ~ back into the repo
chezmoi update            # git pull + apply
chezmoi unmanaged ~/.config
topgrade                  # update pacman/AUR or brew, mise, plugins
```

Machine-only settings stay out of the repo:

- `~/.zshrc.local`: work env vars, tokens, proxies (sourced last by `.zshrc`)
- `~/.config/git/config.local`: work URL rewrites, signing keys

## Repo layout

```
home/                      chezmoi source (see .chezmoiroot)
  dot_zshrc                → ~/.zshrc
  dot_zsh_plugins.txt      → ~/.zsh_plugins.txt (antidote plugin list)
  dot_zprofile             → ~/.zprofile (Homebrew, mise shims)
  dot_vimrc, dot_tmux.conf, dot_xinitrc, dot_xprofile, dot_Xresources, dot_bash_profile
  dot_config/              → ~/.config/
  .chezmoi.toml.tmpl       per-machine questions
  .chezmoiignore           per-OS lists + never-track list
  dot_local/bin/executable_dots  → ~/.local/bin/dots
  .chezmoiexternal.toml    git repos chezmoi clones
background/background/     wallpapers
scripts/                   install.sh, install-mac.sh, lib.sh, package lists
KEYBINDINGS.md             key reference
```

## Packages

**New packages install themselves.** Add a line to `scripts/pkglist.txt`,
`scripts/pkglist-aur.txt` or `scripts/Brewfile` and run `dots sync`. On each
machine, the next `dots sync` (or `chezmoi apply`) sees the list changed and
runs the installer's package step (asking for your sudo password on Arch).
That step is `home/.chezmoiscripts/run_onchange_after_install-packages.sh.tmpl`;
by hand it's `scripts/install.sh --packages-only` or
`scripts/install-mac.sh --packages-only`. On Arch it does a full `pacman -Syu`
first, as Arch expects.

Removing a line doesn't uninstall anything: do that by hand.

Arch lists are grouped by purpose with `#` comments. To find packages you've
installed but not listed:

```bash
comm -13 <(sed 's/#.*//;/^\s*$/d;s/\s//g' scripts/pkglist.txt | sort) <(pacman -Qqen | sort)
comm -13 <(sed 's/#.*//;/^\s*$/d;s/\s//g' scripts/pkglist-aur.txt | sort) <(pacman -Qqem | sort)
```

On macOS, `brew bundle check --file=scripts/Brewfile` shows what's missing and
`brew bundle cleanup --file=scripts/Brewfile` what's installed but not listed.

## Notes

- **Per-project environment variables**: put them in the project's `mise.toml`
  and they load when you `cd` in and unload when you leave (no direnv needed).
  Run `mise trust` once in the project.

  ```toml
  [env]
  API_URL = "http://localhost:3000"
  NODE_OPTIONS = "--max-old-space-size=4096"
  ```

- **Monitor profiles** (Arch): set the layout once (the `xrandr` line in
  `~/.xprofile` or `arandr`), then `autorandr --save desk` and
  `dots add --linux ~/.config/autorandr`. From then on autorandr applies the
  right profile at login and when you plug screens in or out; with no saved
  profile `.xprofile` falls back to the fixed layout.
- **picom** (`home/dot_config/picom/`): compositor, for tearing only; full-screen
  games skip it. **gammastep** (`home/dot_config/gammastep/`): warmer screen
  19:00–7:00 by clock, no location needed; `pkill -USR1 gammastep` toggles it.

- **i3** (`home/dot_config/i3/`): `config.d/` holds bind, startup, bar and color.
  Mod is Alt (`Mod1`).
- **Monitors** (`home/dot_xprofile`): DisplayPort-2 primary at 144 Hz,
  DisplayPort-1 left, DisplayPort-0 right. `.xinitrc` sources `.xprofile`.
- **Vim**: ALE lints and fixes on save (prettier, eslint, black, gofmt...);
  coc.nvim provides LSP. Project `.editorconfig` files are honoured.
- **tmux**: prefix Ctrl-a; copying goes to the system clipboard through
  tmux-yank (xclip / pbcopy) and OSC 52.
- **urxvt** (`home/dot_Xresources`): apply changes with `xrdb ~/.Xresources`.
