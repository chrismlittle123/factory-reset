#!/bin/bash

# Page kit setup: run after ./setup-github.sh, which gives git access to the
# private repos.
#
# Clones page-kit and links it in for every Claude Code and Codex session, so
# either can make a page in an approved style and get answers back from it.
#
# Safe to run again: an existing clone is pulled, not cloned twice.

set -euo pipefail

REPO="$HOME/GitHub/personal/page-kit"

if [ -d "$REPO/.git" ]; then
    echo "  ✓ page-kit is cloned: pulling"
    git -C "$REPO" pull --ff-only --quiet
else
    echo "  → cloning page-kit"
    mkdir -p "$(dirname "$REPO")"
    git clone --quiet "git@github.com:chrismlittle123/page-kit.git" "$REPO"
fi
"$REPO/install.sh"
