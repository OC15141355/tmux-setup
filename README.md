# tmux-setup

Portable tmux config + one-shot installer for a fresh Linux box (built for a
RHEL AWS workspace, works on Amazon Linux / Fedora / Debian too).

Public on purpose: clone it anonymously, no credentials needed.

## Install

```bash
git clone https://github.com/OC15141355/tmux-setup.git ~/tmux-setup
cd ~/tmux-setup
./install.sh
```

`install.sh` is idempotent — it:
1. installs `tmux` + `git` (dnf → yum → apt),
2. installs `xclip`/`xsel` if available (system-clipboard yank; optional),
3. symlinks `~/.tmux.conf` → this repo (backs up any existing one to `.bak`),
4. installs TPM + all plugins headlessly.

Then just run `tmux`.

## For Claude Code (run this on the work box)

> Clone `https://github.com/OC15141355/tmux-setup.git` and run `./install.sh`.
> It sets up tmux with the config in `tmux/.tmux.conf`. If `install.sh` can't
> install a clipboard tool, that's fine — continue; copying still works inside
> tmux. After it finishes, verify with `tmux new -d -s test && tmux ls && tmux kill-session -t test`.

## What you get

- **Prefix is `Ctrl-a`** (not the default `Ctrl-b`). Press it, release, then the command key. The prefix is *silent* — nothing shows until the next key.
- Mouse on, big scrollback, vi copy mode, sane splits, catppuccin theme.
- Sessions auto-save every 15 min and restore on launch (resurrect + continuum).

### Cheatsheet

| Keys | Does |
|---|---|
| `tmux new -s NAME` / `tmux a -t NAME` | new / attach session |
| `prefix d` | detach (leaves it running) |
| `prefix s` | switch sessions |
| `prefix c` · `prefix ,` · `prefix 1-9` | new / rename / jump window |
| `prefix \|` · `prefix -` | split side-by-side / top-bottom |
| `prefix ← ↑ ↓ →` | move between panes |
| `prefix z` | zoom pane fullscreen (toggle) |
| `prefix V` | layout: one big pane left, rest stacked right |
| `prefix x` | close pane |
| `prefix [` … `v` … `y` … `q` | copy mode: select & yank, then quit |
| `prefix r` | reload config |
| `prefix ?` | list every binding |

## Notes

- **Clipboard on RHEL:** `xclip`/`xsel` live in EPEL. If they don't install, copy still works *within* tmux — you just won't get OS-clipboard integration until EPEL is enabled.
- **Separate from my personal dotfiles by design.** This is a standalone copy of the config, not linked to any private repo. Edit it here independently.
- Update later with: `git -C ~/tmux-setup pull && ~/tmux-setup/install.sh`
