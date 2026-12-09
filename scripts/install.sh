#!/usr/bin/env bash
set -euo pipefail

# One-click installer for jeniuscodexcomputeruse v1.1.0 across:
# 1. Antigravity Desktop & CLI (~/.gemini/config/skills/jeniuscodexcomputeruse)
# 2. Gemini CLI (~/.gemini/skills/jeniuscodexcomputeruse)
# 3. Claude Code CLI & Claude Desktop (~/.claude/skills/jeniuscodexcomputeruse)
# 4. OpenAI GPT Codex CLI (~/.codex/skills/jeniuscodexcomputeruse)
# 5. Standard Agent Skills & Cursor (~/.agents/skills, ~/.cursor/skills)

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_SRC="$(cd "$SCRIPT_DIR/.." && pwd)"
SKILL_NAME="jeniuscodexcomputeruse"

if [ ! -f "$SKILL_SRC/SKILL.md" ]; then
  echo "Error: SKILL.md not found in $SKILL_SRC" >&2
  exit 1
fi

CANONICAL_DIR="$HOME/.gemini/config/skills/$SKILL_NAME"
mkdir -p "$HOME/.gemini/config/skills"

if [ "$SKILL_SRC" != "$CANONICAL_DIR" ]; then
  rm -rf "$CANONICAL_DIR"
  cp -R "$SKILL_SRC" "$CANONICAL_DIR"
fi

chmod +x "$CANONICAL_DIR/scripts/"*.sh "$CANONICAL_DIR/scripts/"*.py 2>/dev/null || true

link_target() {
  local parent_dir="$1"
  local label="$2"
  mkdir -p "$parent_dir"
  local dest="$parent_dir/$SKILL_NAME"
  rm -rf "$dest"
  ln -s "$CANONICAL_DIR" "$dest"
  echo "  [OK] $label -> $dest"
}

echo "Installing $SKILL_NAME v1.1.0 (Auto-Close Terminal Edition)..."
echo "  [OK] Antigravity Desktop & CLI -> $CANONICAL_DIR"
link_target "$HOME/.gemini/skills" "Gemini CLI (~/.gemini/skills)"
link_target "$HOME/.claude/skills" "Claude Code CLI & Claude Desktop (local)"
link_target "$HOME/.codex/skills" "OpenAI GPT Codex CLI"
link_target "$HOME/.agents/skills" "Standard Agent Skills (~/.agents/skills)"
if [ -d "$HOME/.cursor" ]; then
  link_target "$HOME/.cursor/skills" "Cursor Skills (~/.cursor/skills)"
fi

echo ""
echo "Done! Installed $SKILL_NAME v1.1.0 across all supported AI agents."
