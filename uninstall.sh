#!/usr/bin/env bash
# Remove symlinks installed by install.sh. Real files are left untouched.
# Backups in ~/.dotfiles-backup/ are not restored automatically — restore manually if needed.

set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

unlink_if_ours() {
  local dst="$1"
  if [[ -L "$dst" && "$(readlink "$dst")" == "$REPO/"* ]]; then
    rm "$dst"
    echo "  rm   $dst"
  else
    echo "  skip $dst (not our symlink)"
  fi
}

echo "Removing symlinks pointing into $REPO"

unlink_if_ours "$HOME/.config/ghostty/config"
unlink_if_ours "$HOME/.config/ghostty/shaders"
unlink_if_ours "$HOME/.config/nvim/init.lua"
unlink_if_ours "$HOME/.config/nvim/lazy-lock.json"
unlink_if_ours "$HOME/.config/nvim/lua"
unlink_if_ours "$HOME/.config/tmux/tmux.conf"
unlink_if_ours "$HOME/.tmux.conf"
unlink_if_ours "$HOME/.hammerspoon/init.lua"

echo "Done. Backups (if any) are in ~/.dotfiles-backup/"
