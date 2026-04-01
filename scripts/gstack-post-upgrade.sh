#!/usr/bin/env bash
# Post-upgrade hook for gstack skills:
# 1. Patches preamble-tier to 99 so descriptions aren't loaded into context
# 2. Renames any short-name symlinks to gstack-* prefix
# 3. Trims multi-line descriptions to single lines (saves ~2k tokens/conversation)

SKILLS_DIR="$HOME/.claude/skills"
GSTACK_DIR="$SKILLS_DIR/gstack"

# --- Patch preamble-tier in all gstack SKILL.md files ---
for skill_md in "$GSTACK_DIR"/*/SKILL.md; do
  [ -f "$skill_md" ] || continue
  if grep -q '^preamble-tier:' "$skill_md"; then
    sed -i '' 's/^preamble-tier:.*/preamble-tier: 99/' "$skill_md"
  else
    # Insert preamble-tier after the name: line
    sed -i '' '/^name:/a\
preamble-tier: 99' "$skill_md"
  fi
done

# --- Rename short-name symlinks to gstack-* prefix ---
# Known gstack skill directories (excluding gstack-upgrade which already has prefix)
for link in "$SKILLS_DIR"/*; do
  [ -L "$link" ] || continue
  name="$(basename "$link")"
  target="$(readlink "$link")"

  # Skip if already prefixed or not pointing into gstack/
  case "$name" in gstack-*) continue ;; esac
  case "$target" in gstack/*) ;; *) continue ;; esac

  # Skip non-gstack symlinks (apple-notes, journal, etc.)
  rm "$link"
  ln -s "$target" "$SKILLS_DIR/gstack-$name"
done

# --- Trim multi-line descriptions to single lines ---
python3 "$HOME/.claude/scripts/trim-gstack-descriptions.py" 2>/dev/null
