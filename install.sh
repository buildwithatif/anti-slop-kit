#!/usr/bin/env bash
set -euo pipefail

# Installs all anti-slop-kit skills into either:
#   - Global Antigravity config (~/.gemini/config/skills) [default]
#   - A specific project directory (./install.sh /path/to/project)
# Optionally copies a brand DESIGN.md into the project root:
#   ./install.sh /path/to/project linear

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_DIR="${1:-}"
BRAND="${2:-}"

if [ -z "$TARGET_DIR" ]; then
  DEST="$HOME/.gemini/config/skills"
  echo "Installing skills globally to: $DEST"
else
  DEST="$TARGET_DIR/.agents/skills"
  echo "Installing skills into project: $DEST"
fi

mkdir -p "$DEST"
for skill_path in "$SCRIPT_DIR/.agents/skills"/*; do
  [ -d "$skill_path" ] || continue
  skill_name="$(basename "$skill_path")"
  rm -rf "$DEST/$skill_name"
  cp -r "$skill_path" "$DEST/$skill_name"
  echo "  + $skill_name"
done

if [ -n "$BRAND" ] && [ -n "$TARGET_DIR" ]; then
  BRAND_FILE="$SCRIPT_DIR/design-md/$BRAND/DESIGN.md"
  if [ -f "$BRAND_FILE" ]; then
    cp "$BRAND_FILE" "$TARGET_DIR/DESIGN.md"
    echo "Copied DESIGN.md ($BRAND) -> $TARGET_DIR/DESIGN.md"
  else
    echo "Brand '$BRAND' not found in $SCRIPT_DIR/design-md/"
    echo "Available brands:"
    ls "$SCRIPT_DIR/design-md" | tr '\n' ' '
    echo ""
    exit 1
  fi
fi

echo "Done! All $(ls -1 "$SCRIPT_DIR/.agents/skills" | wc -l | tr -d ' ') skills installed."
