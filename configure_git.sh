#!/usr/bin/env bash
set -euo pipefail

config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/git"
config="$config_dir/config.local"
mkdir -p "$config_dir"

read -r -p "Git name: " name
read -r -p "Git email: " email

git config --file "$config" user.name "$name"
git config --file "$config" user.email "$email"

echo "Saved Git identity to $config"
