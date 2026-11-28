#!/bin/bash
# Optional: installs clana (second Claude Code account), not part of install.sh.
# realpath requires coreutils: brew install coreutils
SCRIPT_DIR=$(dirname "$(realpath "$0")")

mkdir -p ~/.local/bin
printf 'installing clana runner via a symlink:\nln -sfn %s %s\n' "$SCRIPT_DIR/clana-run.sh" ~/.local/bin/clana
ln -sfn "$SCRIPT_DIR/clana-run.sh" ~/.local/bin/clana

case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) printf '~/.local/bin is not on PATH; add to ~/.zprofile:\nexport PATH="$PATH:$HOME/.local/bin"\n' ;;
esac
