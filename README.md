# dotfiles

Configs for ghostty, hammerspoon, nvim, and tmux.

## Install

```bash
git clone <repo-url> ~/dotfiles
cd ~/dotfiles
./install.sh
```

Existing configs at the target paths are moved to `~/.dotfiles-backup/<timestamp>/` before being replaced with symlinks into this repo.

### tmux location

By default `tmux.conf` is installed at `~/.config/tmux/tmux.conf` (XDG, tmux 3.1+). To use the legacy `~/.tmux.conf` path:

```bash
TMUX_LEGACY=1 ./install.sh
```

## Uninstall

```bash
./uninstall.sh
```

Removes only symlinks that point into this repo. Real files are left alone. Restore from `~/.dotfiles-backup/` manually if needed.

## Layout

```
ghostty/             -> ~/.config/ghostty/
hammerspoon/init.lua -> ~/.hammerspoon/init.lua
nvim/                -> ~/.config/nvim/
tmux/tmux.conf       -> ~/.config/tmux/tmux.conf  (or ~/.tmux.conf with TMUX_LEGACY=1)
```
