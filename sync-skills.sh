#!/usr/bin/env bash
# Copy the real contents of every skill linked in .agent/skills into skills/,
# so the repo holds the files themselves rather than symlinks to ~/.claude/skills.
set -euo pipefail

cd "$(dirname "$0")"
mkdir -p skills

for link in .agent/skills/*; do
  name=$(basename "$link")
  rsync -aL --delete \
    --exclude .DS_Store --exclude __pycache__ --exclude node_modules --exclude .git \
    "$link/" "skills/$name/"
done

# Drop copies of skills that are no longer linked.
for dir in skills/*; do
  [ -e ".agent/skills/$(basename "$dir")" ] || rm -rf "$dir"
done

echo "Synced $(ls skills | wc -l | tr -d ' ') skills into skills/"
