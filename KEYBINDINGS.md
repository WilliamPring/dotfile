# Keybindings Reference

**Legend:** `Mod` = Alt | `Super` = Windows key | `Prefix` = Ctrl-a (tmux)

---

## i3 (Window Manager)

### Focus & Movement
| Key | Action |
|-----|--------|
| `Mod+h/j/k/l` | Focus left/down/up/right |
| `Mod+Arrow` | Focus (arrow keys) |
| `Mod+Shift+h/j/k/l` | Move window left/down/up/right |
| `Mod+Shift+Arrow` | Move window (arrow keys) |

### Workspaces
| Key | Action |
|-----|--------|
| `Mod+1–0` | Switch to workspace 1–10 |
| `Mod+Shift+1–0` | Move window to workspace 1–10 |
| `Super+Mod+j` | Next workspace |
| `Super+Mod+;` | Previous workspace |

### Layout
| Key | Action |
|-----|--------|
| `Mod+\` or `Mod+\|` | Split horizontal |
| `Mod+-` | Split vertical |
| `Mod+s` | Stacking layout |
| `Mod+w` | Tabbed layout |
| `Mod+e` | Toggle split |
| `Mod+x` | Toggle all layouts |
| `Mod+Shift+Space` | Toggle floating |
| `Mod+a` | Focus parent container |
| `Mod+r` | Enter resize mode |

### Resize Mode (after `Mod+r`)
| Key | Action |
|-----|--------|
| `h/l` | Shrink/grow width |
| `j/k` | Grow/shrink height |
| `Arrow keys` | Same as above |
| `Enter` / `Escape` / `Mod+r` | Exit resize mode |

### Apps & System
| Key | Action |
|-----|--------|
| `Mod+d` | apptray (app launcher) |
| `Mod+Tab` | apptray window switcher |
| `Mod+Shift+d` | apptray command runner |
| `Mod+Shift+e` | apptray System tab, on Lock screen: quick settings, then lock / suspend / log out / reboot / shut down (log out, reboot and shut down ask twice) |
| `Mod+n` | Night light (gammastep) on / off; also click it in the bar |
| `Mod+Shift+q` / `Mod+F4` | Kill window |
| `Mod+m` | Toggle mute (`wpctl`) |
| `Mod+Shift+p` / `Print` | Screenshot an area (flameshot): drag, annotate, `Ctrl+C` copy / `Ctrl+S` save |
| `Shift+Print` | Screenshot all screens to the clipboard |
| `Mod+b` | Bitwarden → workspace 3 |
| `Super+Mod+f` | Firefox |
| `Super+Mod+m` | Thunar → workspace 3 |
| `Mod+;` | Scratchpad show |
| `Mod+Ctrl+Shift+;` | Move to scratchpad |
| `Mod+Ctrl+Shift+l` | Lock screen (i3lock) |
| `Mod+BackSpace` | Dismiss notification (dunst) |
| `Mod+Shift+BackSpace` | Recall last notification |
| `Mod+Shift+b` | Toggle i3 bar |
| `Mod+Shift+c` | Reload i3 config |
| `Mod+Shift+r` | Restart i3 |

---

## tmux

**Prefix:** `Ctrl-a`

### Panes
| Key | Action |
|-----|--------|
| `Prefix+\|` | Split horizontal (opens in current dir) |
| `Prefix+-` | Split vertical (opens in current dir) |
| `Prefix+h/j/k/l` | Move between panes |
| `Prefix+H/J/K/L` | Resize pane (repeatable) |
| `Prefix+S` | Sync panes toggle |

### Windows
| Key | Action |
|-----|--------|
| `Prefix+c` | New window (opens in current dir) |
| `Prefix+Ctrl-h` | Previous window |
| `Prefix+Ctrl-l` | Next window |
| `Prefix+R` | Reload tmux.conf (tmux-sensible) |

### Copy Mode (vi)
| Key | Action |
|-----|--------|
| `Prefix+[` | Enter copy mode |
| `v` | Begin selection |
| `Ctrl-v` | Toggle block (rectangle) selection |
| `y` | Copy to system clipboard (tmux-yank: xclip / pbcopy) |
| `Enter` | Copy and leave copy mode |
| `Prefix+P` | Paste buffer |

---

## Vim

### Custom Mappings
**Leader** = `Space`

| Key | Action |
|-----|--------|
| `Y` | Yank to end of line (like `D`/`C`) |
| `Leader h` | Clear search highlight |
| `Ctrl-h/j/k/l` | Move between splits |
| `]b` / `[b` | Next / previous buffer |
| `Leader b` | List buffers and pick one |
| `Leader d` | Close buffer |
| `Leader v` / `Leader s` | Vertical / horizontal split |
| `]e` / `[e` | Move line (or selection) down / up |
| `Leader p` (visual) | Paste without overwriting the register |
| `Leader x` | Delete without yanking |
| `Leader w` / `Leader q` / `Leader Q` | Save / quit / quit all without saving |
| `Leader r` | Replace word under cursor in file |
| `Leader e` / `Leader f` | File browser (netrw) / `:find` |
| `Leader cl` | `console.log` the word or selection |
| `Leader ,` / `Leader .` | Edit / reload vimrc |

### Completion and code (coc.nvim + ALE)
| Key | Action |
|-----|--------|
| `Tab` / `Shift-Tab` | Next / previous completion |
| `Enter` | Accept completion |
| `gd` / `gy` / `gi` / `gr` | Definition / type / implementation / references |
| `K` | Hover docs |
| `Leader rn` | Rename symbol |
| `Leader ca` | Code action |
| `[g` / `]g` | Previous / next coc diagnostic |
| `Leader cd` | List diagnostics |
| `Leader an` / `Leader ap` | Next / previous ALE problem |
| `Leader af` | Run ALE fixers now (also runs on save) |

### Built-in Vim keys
| Key | Action |
|-----|--------|
| `h/j/k/l` | Move left/down/up/right |
| `/` | Search forward |
| `n/N` | Next/previous match |
| `dd` | Delete line |
| `yy` | Yank line |
| `p` / `P` | Paste after/before |
| `u` | Undo |
| `Ctrl-r` | Redo |
| `gg` / `G` | Top / bottom of file |
| `:w` / `:q` / `:wq` | Save / quit / save+quit |

---

## Zsh (Shell)

The shell runs in **vi mode**: `Esc` for normal mode, `i`/`a` back to insert.

### Custom Bindings
| Key | Action |
|-----|--------|
| `Ctrl-P` | Accept autosuggestion |
| `Up` / `Down` | Search history for what's typed so far |
| `k` / `j` (normal mode) | Same, in normal mode |
| `Ctrl-R` | Fuzzy history search (fzf) |
| `Ctrl-T` | Fuzzy file picker, with a `bat` preview (fzf) |
| `Alt-C` | Fuzzy cd, with a folder-tree preview (fzf) |
| `Tab` | Completions open in fzf (fzf-tab): type to filter, `Enter` picks, `<` / `>` switch groups |
| `vim **<Tab>` | Fuzzy-pick a path for any command (fzf); skips .gitignore'd files |
| `z <part>` | Jump to a frequent directory (zoxide) |

### Useful Aliases
| Alias | Command |
|-------|---------|
| `ll` | `eza -la --git` (newest first), or `ls -lath` without eza |
| `fm` | `yazi` (file manager) |
| `y` | `yazi`, then cd to where you quit |
| `ta` | `tmux attach -t` |
| `tn` | `tmux new -s` |
| `tl` | `tmux list-sessions` |
| `nb` | `newsboat` |
| `cbg` | Random wallpaper (Linux) |
| `reload-shell` | `exec zsh` (fresh shell) |
| `:q` | `exit` |
| `xl` | `xrdb -load ~/.Xresources` (Linux) |
| `gst`, `gco`, `gp`, ... | oh-my-zsh git aliases |

---

## Kitty (Terminal)

**kitty_mod** = `Ctrl+Shift`. On macOS, left Option acts as Alt.

### Clipboard
| Key | Action |
|-----|--------|
| `kitty_mod+c` | Copy to clipboard |
| `kitty_mod+v` | Paste from clipboard |
| `kitty_mod+s` / `Shift+Insert` | Paste from selection |

### Scrollback
| Key | Action |
|-----|--------|
| `kitty_mod+Up/k` | Scroll line up |
| `kitty_mod+Down/j` | Scroll line down |
| `kitty_mod+PageUp` | Scroll page up |
| `kitty_mod+PageDown` | Scroll page down |
| `kitty_mod+Home` | Scroll to top |
| `kitty_mod+End` | Scroll to bottom |
| `kitty_mod+h` | Browse scrollback in pager |
| `kitty_mod+/` | Search scrollback |

### Windows
| Key | Action |
|-----|--------|
| `kitty_mod+Enter` | New window |
| `kitty_mod+w` | Close window |
| `kitty_mod+]` / `[` | Next/previous window |
| `kitty_mod+r` | Resize window |
| `kitty_mod+1–9` | Focus window by number |

### Tabs
| Key | Action |
|-----|--------|
| `kitty_mod+Right` / `Ctrl+Tab` | Next tab |
| `kitty_mod+Left` / `Ctrl+Shift+Tab` | Previous tab |
| `kitty_mod+t` | New tab |
| `kitty_mod+q` | Close tab |
| `kitty_mod+.` / `,` | Move tab forward/backward |
| `kitty_mod+Alt+t` | Set tab title |

### Font Size
| Key | Action |
|-----|--------|
| `kitty_mod+=` / `+` | Increase font size |
| `kitty_mod+-` | Decrease font size |
| `kitty_mod+Backspace` | Reset font size |

### Misc
| Key | Action |
|-----|--------|
| `kitty_mod+F11` | Toggle fullscreen |
| `kitty_mod+F5` | Reload kitty.conf |
| `kitty_mod+u` | Unicode input |
| `kitty_mod+e` | Open URL with hints |
| `kitty_mod+F1` | Show kitty docs |
| `kitty_mod+F3` | Command palette |

---

## AeroSpace (macOS)

Mirrors i3: `Alt+h/j/k/l` focus, `Alt+Shift+h/j/k/l` move, `Alt+1–9` workspace,
`Alt+Shift+1–9` move to workspace, `Alt+e` toggle split direction, `Alt+w`
accordion (like tabbed), `Alt+f` fullscreen, `Alt+Shift+Space` float,
`Alt+Shift+q` close, `Alt+r` resize mode, `Alt+Enter` kitty, `Alt+Shift+c` reload.

---

## Yazi (File Manager)

Yazi uses default bindings (no custom keymap configured). Key defaults:

| Key | Action |
|-----|--------|
| `h/j/k/l` | Navigate |
| `Enter` | Open file/dir |
| `y` | Yank (copy) |
| `x` | Cut |
| `p` | Paste |
| `d` | Trash |
| `D` | Delete permanently |
| `r` | Rename |
| `a` | Create file/dir |
| `/` | Filter |
| `f` | Find |
| `s` | Search |
| `z` | Jump (zoxide) |
| `.` | Toggle hidden files |
| `q` | Quit |
