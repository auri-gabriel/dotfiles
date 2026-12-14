#!/bin/bash

WIKI_DIR="$HOME/vimwiki"

cd "$WIKI_DIR" || exit

# Pull the latest changes from the remote repository
git pull

# add changes
git add .

if ! git diff --cached --quiet; then
    git commit -m "Auto-sync Vim Wiki $(date -R)"
    git pull --rebase
    git push
fi
