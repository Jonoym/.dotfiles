#!/usr/bin/env bash
# Symlink configs from this repo into their live locations.
# Existing files are moved to a timestamped backup directory before being replaced.
#
# Usage:
#   ./install.sh                   # tmux config goes to ~/.config/tmux/tmux.conf (XDG)
#   TMUX_LEGACY=1 ./install.sh     # tmux config goes to ~/.tmux.conf (legacy)

set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
TMUX_LEGACY="${TMUX_LEGACY:-0}"

link() {
  local src="$1" dst="$2"

  if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
    echo "  ok   $dst"
    return
  fi

  if [[ -e "$dst" || -L "$dst" ]]; then
    mkdir -p "$BACKUP_DIR$(dirname "$dst")"
    mv "$dst" "$BACKUP_DIR$(dirname "$dst")/"
    echo "  back $dst -> $BACKUP_DIR"
  fi

  mkdir -p "$(dirname "$dst")"
  ln -s "$src" "$dst"
  echo "  link $dst"
}

clone() {
  local url="$1" dst="$2"

  if [[ -d "$dst/.git" ]]; then
    echo "  ok   $dst"
    return
  fi

  mkdir -p "$(dirname "$dst")"
  git clone --depth 1 "$url" "$dst"
  echo "  clone $dst"
}

echo "Installing dotfiles from $REPO"

echo "ghostty:"
link "$REPO/ghostty/config"  "$HOME/.config/ghostty/config"
link "$REPO/ghostty/shaders" "$HOME/.config/ghostty/shaders"

echo "nvim:"
link "$REPO/nvim/init.lua"       "$HOME/.config/nvim/init.lua"
link "$REPO/nvim/lazy-lock.json" "$HOME/.config/nvim/lazy-lock.json"
link "$REPO/nvim/lua"            "$HOME/.config/nvim/lua"

echo "hammerspoon:"
link "$REPO/hammerspoon/init.lua" "$HOME/.hammerspoon/init.lua"

echo "tmux:"
if [[ "$TMUX_LEGACY" == "1" ]]; then
  link "$REPO/tmux/tmux.conf" "$HOME/.tmux.conf"
else
  link "$REPO/tmux/tmux.conf" "$HOME/.config/tmux/tmux.conf"
fi

echo "tmux plugins:"
clone "https://github.com/tmux-plugins/tpm"   "$HOME/.tmux/plugins/tpm"
clone "https://github.com/catppuccin/tmux"    "$HOME/.config/tmux/plugins/catppuccin/tmux"
if [[ -x "$HOME/.tmux/plugins/tpm/bin/install_plugins" ]]; then
  "$HOME/.tmux/plugins/tpm/bin/install_plugins" >/dev/null
  echo "  tpm  installed plugins"
fi

if [[ -d "$BACKUP_DIR" ]]; then
  echo
  echo "Backups saved to: $BACKUP_DIR"
fi
echo "Done."
