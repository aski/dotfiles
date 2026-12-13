#!/bin/sh
set -eu

DOTFILES_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
SOURCE_DIR="$DOTFILES_DIR/home"
TARGET_DIR="$HOME"
BACKUP_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/backups/$(date +%Y%m%d_%H%M%S)"

find "$SOURCE_DIR" -mindepth 1 \( -type f -o -type l \) | while IFS= read -r src; do
    rel_path="${src#"$SOURCE_DIR"/}"

    case "$rel_path" in
            .*|*/.*|*.md) continue ;;
    esac

    mapped_path=$(printf '%s\n' "$rel_path" | sed 's|^dot_|.|; s|/dot_|/.|g')
    dest="$TARGET_DIR/$mapped_path"

    if [ -L "$dest" ] && [ "$(readlink -- "$dest")" = "$src" ]; then
        continue
    fi

    mkdir -p "$(dirname -- "$dest")"

    if [ -e "$dest" ] && [ ! -L "$dest" ]; then
        if [ -f "$dest" ] && [ -f "$src" ] && ! cmp -s -- "$dest" "$src"; then
            printf 'Diff for %s:\n' "$dest" | sed "s|$HOME|~|g"
            diff -u --color=auto -- "$dest" "$src" || true
        fi

        mkdir -p "$BACKUP_DIR/$(dirname -- "$mapped_path")"
        mv "$dest" "$BACKUP_DIR/$mapped_path"
        printf 'Backed up %s' "$dest" | sed "s|$HOME|~|g"
    fi

    ln -sfn "$src" "$dest"
    printf 'Linked %s -> %s\n' "$dest" "$src" | sed "s|$HOME|~|g"
done
