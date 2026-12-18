#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if command -v brew >/dev/null 2>&1; then
    brew bundle --file="$DIR/Brewfile"
elif command -v dnf >/dev/null 2>&1; then
    xargs -a "$DIR/dnf-packages.txt" sudo dnf install -y
    if ! command -v ghostty >/dev/null 2>&1; then
        # ghostty isn't in Fedora's repos; this community COPR is the usual source
        echo "installing ghostty from the scottames/ghostty COPR (third-party repo)"
        sudo dnf copr enable -y scottames/ghostty
        sudo dnf install -y ghostty
    fi
elif command -v apt >/dev/null 2>&1; then
    sudo apt update
    xargs -a "$DIR/apt-packages.txt" sudo apt install -y
    echo "ghostty not in apt: install manually (https://ghostty.org)"
else
    echo "no brew, dnf or apt found" >&2
    exit 1
fi

mkdir -p "$HOME/.config"
for d in nvim tmux ghostty; do
    target="$HOME/.config/$d"
    # ln -sfn can't replace a real directory (it would link inside it), so move it aside
    if [ -e "$target" ] && [ ! -L "$target" ]; then
        backup="$target.bak.$(date +%Y%m%d%H%M%S)"
        echo "backing up existing $target to $backup"
        mv "$target" "$backup"
    fi
    ln -sfn "$DIR/$d" "$target"
done

echo "done"
