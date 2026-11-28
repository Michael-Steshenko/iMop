#!/bin/bash
# realpath requires coreutils: brew install coreutils
SCRIPT_DIR=$(dirname "$(realpath "$0")")

# install hammerspoon config files
sh "$SCRIPT_DIR/.hammerspoon/install.sh"

install_symlink() {
    local label="$1"
    local src="$2"
    local dst="$3"
    mkdir -p "$(dirname "$dst")"
    # -s: symbolic link
    # -f: force — removes the destination if it exists
    # -n: treat the destination as a normal file (otherwise file will be placed inside)
    printf 'installing %s via a symlink:\nln -sfn %s %s\n' "$label" "$src" "$dst"
    ln -sfn "$src" "$dst"
}

install_symlink "ghostty config" "$SCRIPT_DIR/ghostty/config" ~/.config/ghostty/config
install_symlink "finicky config" "$SCRIPT_DIR/finicky/.finicky.ts" ~/.finicky.ts
install_symlink "agy statusline" "$SCRIPT_DIR/agyStatusline.py" ~/.gemini/antigravity-cli/agyStatusline.py
install_symlink "claude statusline" "$SCRIPT_DIR/claudeStatusline.py" ~/.claude/statusline.py
install_symlink "clana runner" "$SCRIPT_DIR/clana-run.sh" ~/.local/bin/clana
