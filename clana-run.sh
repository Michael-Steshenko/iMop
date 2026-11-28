#!/bin/bash
set -u

PRIMARY_DIR="$HOME/.claude"
CLANA_DIR="$HOME/.claude-clana"

SHARED_FILES=(
    "settings.json"
    "settings.local.json"
    "CLAUDE.md"
    "history.jsonl"
    "keybindings.json"
)

SHARED_DIRS=(
    "agents"
    "commands"
    "hooks"
    "skills"
    "plugins"
    "projects"
    "plans"
    "todos"
    "tasks"
    "file-history"
    "session-env"
    "output-styles"
)

sync_clana_links() {
    mkdir -p "$PRIMARY_DIR" "$CLANA_DIR" || {
        echo "clana: failed to create config directories" >&2
        return 1
    }

    local name src dst
    for name in "${SHARED_FILES[@]}"; do
        src="$PRIMARY_DIR/$name"
        dst="$CLANA_DIR/$name"

        if [ -e "$dst" ] && [ ! -L "$dst" ]; then
            if [ -d "$dst" ]; then
                echo "clana: $dst is a directory, expected a file; skipping" >&2
                continue
            fi
            # Claude Code replaced the link with a real file; keep the newer copy.
            if [ ! -e "$src" ] || [ "$dst" -nt "$src" ]; then
                cp -f "$dst" "$src" || {
                    echo "clana: failed to copy $dst -> $src" >&2
                    continue
                }
            fi
            rm -f "$dst" || {
                echo "clana: failed to remove $dst" >&2
                continue
            }
        fi

        if [ -e "$src" ]; then
            if [ ! -L "$dst" ] || [ "$(readlink "$dst")" != "$src" ]; then
                ln -sfn "$src" "$dst" || echo "clana: failed to sync symlink for $name" >&2
            fi
        fi
    done

    for name in "${SHARED_DIRS[@]}"; do
        src="$PRIMARY_DIR/$name"
        dst="$CLANA_DIR/$name"

        mkdir -p "$src" || {
            echo "clana: failed to create $src" >&2
            continue
        }
        if [ -L "$dst" ]; then
            if [ "$(readlink "$dst")" != "$src" ]; then
                ln -sfn "$src" "$dst" || echo "clana: failed to sync symlink for $name" >&2
            fi
        elif [ -e "$dst" ]; then
            echo "clana: $dst is a real folder, not a link to $src; merge it manually" >&2
        else
            ln -s "$src" "$dst" || echo "clana: failed to sync symlink for $name" >&2
        fi
    done
}

sync_clana_links
trap sync_clana_links EXIT

CLAUDE_CONFIG_DIR="$CLANA_DIR" claude "$@"
