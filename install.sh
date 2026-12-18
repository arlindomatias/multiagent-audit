#!/usr/bin/env bash
# Link the skills into ~/.claude/skills, so every repository uses this copy. Remove the links to uninstall.
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/skills"
status=0
mkdir -p "$HOME/.claude/skills"
for src in "$root"/*/; do
  src="${src%/}"; dest="$HOME/.claude/skills/$(basename "$src")"
  if [ -L "$dest" ] && [ "$(readlink -f "$dest")" = "$src" ]; then
    echo "Already installed: $dest"
  elif [ -e "$dest" ] || [ -L "$dest" ]; then
    echo "Not installed: $dest already exists and is something else." >&2
    status=1
  else
    ln -s "$src" "$dest"
    echo "Installed: $dest -> $src"
  fi
done
exit $status
