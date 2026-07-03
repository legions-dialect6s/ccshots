#!/usr/bin/env zsh
# cc-image-watch.sh — a live, cross-project image feed for iTerm2.
#
# Watches one or more directories; the instant Claude Code (or anything) writes
# an image, prints a label and renders it inline with imgcat. Because it watches
# the FILESYSTEM, not a terminal, it catches images regardless of which pane or
# CC session produced them — solving the "CC's TUI eats the escape codes" problem.
#
# Run it in its own dedicated iTerm pane and leave it going.
#
#   ./cc-image-watch.sh                       # watches ~/projects
#   ./cc-image-watch.sh ~/projects/moldforge  # scope to one project
#   ./cc-image-watch.sh ~/projects /private/tmp/claude-501  # add CC scratchpads
#
# Env:
#   CC_IMG_WIDTH   max render width (default 500px) so contact sheets don't blow up the pane

if ! command -v fswatch >/dev/null 2>&1; then
  echo "Need fswatch:  brew install fswatch" >&2; exit 1
fi
if ! command -v imgcat >/dev/null 2>&1; then
  echo "Need imgcat: iTerm2 → Install Shell Integration, and run this inside an iTerm pane." >&2; exit 1
fi

if (( $# )); then DIRS=("$@"); else DIRS=("$HOME/projects"); fi
WIDTH="${CC_IMG_WIDTH:-500px}"

typeset -A SEEN

echo "\033[1;32m👁  cc-image-watch\033[0m — watching: ${DIRS[*]}"
echo "   width=${WIDTH} · Ctrl+C to stop\n"

fswatch -0 -r \
  --exclude '/\.git/' --exclude '/node_modules/' \
  --exclude '/\.venv/' --exclude '/\.next/' --exclude '/dist/' \
  "${DIRS[@]}" | while IFS= read -r -d '' path; do
    case "${path:l}" in
      *.png|*.jpg|*.jpeg|*.gif|*.webp|*.heic|*.bmp|*.tiff) ;;
      *) continue ;;
    esac
    [[ -f "$path" ]] || continue
    mt=$(stat -f %m "$path" 2>/dev/null || echo 0)
    [[ "${SEEN[$path]:-}" == "$mt" ]] && continue   # dedupe repeated write events
    SEEN[$path]="$mt"
    sleep 0.3                                        # let the writer finish flushing
    ts=$(date '+%H:%M:%S')
    label="${path#$HOME/projects/}"                  # trim to project-relative
    label="${label#/private/tmp/*/}"                 # trim CC scratchpad prefix
    printf '\n\033[1;36m[%s]\033[0m %s\n' "$ts" "$label"
    imgcat -W "$WIDTH" "$path" 2>/dev/null || echo "  (couldn't render)"
done
