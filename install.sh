#!/usr/bin/env bash
# Link the skill into ~/.claude/skills, so every repository uses this copy. Remove the link to uninstall.
set -euo pipefail
src="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/skills/repo-audit"
dest="$HOME/.claude/skills/repo-audit"
if [ -L "$dest" ] && [ "$(readlink -f "$dest")" = "$src" ]; then
  echo "Already installed: $dest"
elif [ -e "$dest" ] || [ -L "$dest" ]; then
  echo "Not installed: $dest already exists and is something else." >&2
  exit 1
else
  mkdir -p "$(dirname "$dest")"
  ln -s "$src" "$dest"
  echo "Installed: $dest -> $src"
fi
