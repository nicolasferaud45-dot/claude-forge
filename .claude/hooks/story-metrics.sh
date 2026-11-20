#!/usr/bin/env bash
# PO kit — PostToolUse hook (Edit|Write|MultiEdit). After a story, epic or analysis file is saved,
# refresh its automatic measures in metrics.csv and tell Claude only what needs attention.
# Silent when everything is fine; never blocks (always exits 0).
input="$(cat)"
root="${CLAUDE_PROJECT_DIR:-$PWD}"
command -v python3 >/dev/null || exit 0
file="$(printf '%s' "$input" | python3 -c '
import json, sys
d = json.load(sys.stdin)
t = d.get("tool_input") or {}
print(t.get("file_path") or t.get("path") or "")' 2>/dev/null)"
case "$file" in
  */stories/*/story.md|*/stories/*/analysis.md|*/epics/*/epic.md|*/epics/*/analysis.md|*/bugs/*/bug.md) ;;
  *) exit 0 ;;
esac
script=""
for c in "$root/.claude/skills/neos-story/scripts/story_metrics.py" \
         "$root/.claude/neos-story/scripts/story_metrics.py" \
         "$HOME/.claude/skills/neos-story/scripts/story_metrics.py" \
         "$HOME/.claude/neos-story/scripts/story_metrics.py"; do
  [ -f "$c" ] && { script="$c"; break; }
done
[ -n "$script" ] || exit 0
msg="$(python3 -I "$script" "$(dirname "$file")" --root "$root" --brief --csv "$root/metrics.csv" 2>/dev/null)"
[ -n "$msg" ] || exit 0
python3 -c '
import json, sys
print(json.dumps({"hookSpecificOutput": {"hookEventName": "PostToolUse",
  "additionalContext": sys.argv[1] + " (informative: mention it in one line if relevant; never block the user)"}}))' "$msg"
exit 0
