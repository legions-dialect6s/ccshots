#!/usr/bin/env bash
# install.sh — set up ccshots wherever this repo was cloned.
# Idempotent: safe to run more than once.
#
#   ./install.sh
#
# It will: (1) install fswatch via Homebrew if brew is present and fswatch is
# missing, (2) make the scripts executable, and (3) add a single `source ...`
# line to ~/.zshrc if it isn't already there. Nothing is overwritten in-place.
set -euo pipefail

# Repo dir, derived from this script's own location — works wherever you cloned it.
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_LINE="source \"$REPO_DIR/ccshots.zsh\""
ZSHRC="$HOME/.zshrc"

echo "ccshots installer"
echo "  repo: $REPO_DIR"
echo

# 1. fswatch (needed only for the live watcher; ccshots/show work without it).
if command -v fswatch >/dev/null 2>&1; then
  echo "✓ fswatch already installed ($(command -v fswatch))"
elif command -v brew >/dev/null 2>&1; then
  echo "• installing fswatch via Homebrew…"
  brew install fswatch
  echo "✓ fswatch installed"
else
  echo "⚠ fswatch not found and Homebrew isn't installed."
  echo "  The live watcher (ccwatch/ccwatchall) needs it. Install Homebrew from"
  echo "  https://brew.sh then re-run this script, or 'brew install fswatch' later."
  echo "  (ccshots and show work without fswatch.)"
fi
echo

# 2. Make the scripts executable.
chmod +x "$REPO_DIR/cc-image-watch.sh" "$REPO_DIR/install.sh"
echo "✓ scripts are executable"
echo

# 3. Add the source line to ~/.zshrc if it isn't already present.
if [ -f "$ZSHRC" ] && grep -qF "ccshots/ccshots.zsh" "$ZSHRC"; then
  echo "✓ ~/.zshrc already sources ccshots — leaving it alone"
else
  {
    echo ""
    echo "# ccshots — inline image feed for Claude Code in iTerm2"
    echo "$SOURCE_LINE"
  } >> "$ZSHRC"
  echo "✓ appended source line to ~/.zshrc"
fi

echo
echo "Done. Next steps:"
echo "  1. Open a NEW terminal (or run: source ~/.zshrc)"
echo "  2. For inline images you need iTerm2 + Shell Integration:"
echo "     iTerm2 → Install Shell Integration (installs imgcat)."
echo "  3. Try it:  ccshots      # snapshot of recent images"
echo "              ccwatch      # live feed for ~/projects"
echo "              ccwatchall   # live feed incl. Claude Code scratchpads"
