#!/usr/bin/env bash
set -e
DIR="$(cd "$(dirname "$0")" && pwd)"
[ -f ~/.zshrc ] && cp ~/.zshrc ~/.zshrc.bak && echo "Backed up old .zshrc"
ln -sf "$DIR/zshrc" ~/.zshrc
echo "Linked ~/.zshrc -> $DIR/zshrc"
