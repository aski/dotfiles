#!/bin/sh

set -eu

PLUGINS_DIR="$HOME/.local/share/zsh/plugins"
mkdir -p "$PLUGINS_DIR"

for repo in \
    zsh-users/zsh-history-substring-search \
    zsh-users/zsh-completions \
    zsh-users/zsh-autosuggestions \
    zsh-users/zsh-syntax-highlighting
do
    [ -d "$PLUGINS_DIR/$repo" ] || git clone --depth 1 "https://github.com/$repo.git" "$PLUGINS_DIR/$repo" || echo "Failed: $repo" >&2
done

