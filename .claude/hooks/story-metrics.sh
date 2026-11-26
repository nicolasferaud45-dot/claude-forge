#!/usr/bin/env bash
# PO kit — two events, one script, never blocks (always exits 0), costs no tokens when all is fine.
# PostToolUse (Edit|Write|MultiEdit): after a story, epic, bug or analysis file is saved, refresh its
#   automatic measures in metrics.csv and INDEX.md, and tell Claude only what needs attention.
# SessionStart: rebuild INDEX.md (one line per story, bug, epic) so a session reads it instead of every story.
input="$(cat)"
root="${CLAUDE_PROJECT_DIR:-$PWD}"
command -v python3 >/dev/null || exit 0
script=""
for c in "$root/.claude/skills/neos-story/scripts/story_metrics.py" \
         "$root/.claude/neos-story/scripts/story_metrics.py" \
         "$HOME/.claude/skills/neos-story/scripts/story_metrics.py" \
         "$HOME/.claude/neos-story/scripts/story_metrics.py"; do
  [ -f "$c" ] && { script="$c"; break; }
done
[ -n "$script" ] || exit 0
read -r event file <<EOF
$(printf '%s' "$input" | python3 -c '
import json, sys
d = json.load(sys.stdin)
t = d.get("tool_input") or {}
print(d.get("hook_event_name") or "-", t.get("file_path") or t.get("path") or "")' 2>/dev/null)
EOF
if [ "$event" = SessionStart ]; then
  [ -d "$root/stories" ] || [ -d "$root/bugs" ] || [ -d "$root/epics" ] || exit 0
  python3 -I "$script" --index --root "$root" >/dev/null 2>&1
  # Then, on startup, /clear and resume, show the user a short guide in the installed language (po-guide.py).
  guide="$(dirname "$0")/po-guide.py"
  [ -f "$guide" ] && printf '%s' "$input" | CLAUDE_PROJECT_DIR="$root" python3 -I "$guide" --hook 2>/dev/null
  exit 0
fi
case "$file" in
  */stories/*/story.md|*/stories/*/analysis.md|*/epics/*/epic.md|*/epics/*/analysis.md|*/bugs/*/bug.md) ;;
  *) exit 0 ;;
esac
msg="$(python3 -I "$script" "$(dirname "$file")" --root "$root" --brief --csv "$root/metrics.csv" --index 2>/dev/null)"
[ -n "$msg" ] || exit 0
python3 -c '
import json, sys
print(json.dumps({"hookSpecificOutput": {"hookEventName": "PostToolUse",
  "additionalContext": sys.argv[1] + " (informative: mention it in one line if relevant; never block the user)"}}))' "$msg"
exit 0
