# ccshots.zsh — source this from ~/.zshrc:   source ~/projects/ccshots/ccshots.zsh
# (Keep this in the repo; NEVER commit your whole ~/.zshrc — it collects secrets.)

# show <file> — render an image inline in iTerm2, else open in the default app.
# Deliberately NOT named `cat`: shadowing a core Unix command is cute until it
# breaks a pipe or script at 3am.
show() {
  case "${1:l}" in
    *.png|*.jpg|*.jpeg|*.gif|*.webp|*.heic|*.bmp|*.tiff)
      command -v imgcat >/dev/null 2>&1 && imgcat -W 500px "$1" || open "$1" ;;
    *) open "$1" ;;
  esac
}

# ccshots [minutes] — on-demand gallery: show every image modified in the last N
# minutes across all projects (default 30), labeled by project-relative path.
# The controllable counterpart to the live watcher — no flood, run when you want.
#   ccshots          last 30 min
#   ccshots 120      last 2 hours
ccshots() {
  local mins=${1:-30}
  local root=${CC_PROJECTS:-$HOME/projects}
  command -v imgcat >/dev/null 2>&1 || { echo "need imgcat (iTerm shell integration)"; return 1; }
  find "$root" \
      -type d \( -name .git -o -name node_modules -o -name .venv -o -name dist \) -prune -o \
      -type f \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' \
                 -o -iname '*.webp' -o -iname '*.gif' \) -mmin -"$mins" -print 2>/dev/null \
    | sort | while IFS= read -r f; do
        printf '\n\033[1;36m%s\033[0m\n' "${f#$root/}"
        imgcat -W 500px "$f"
      done
}
