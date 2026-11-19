#!/usr/bin/env bash
# Claude Code PreToolUse hook (Bash): runs scripts/check.sh before any `git commit` in this repo and
# blocks the commit (exit 2, reason on stderr for Claude) when a check fails.
input="$(cat)"
cmd="$(printf '%s' "$input" | python3 -c 'import json,sys; print(json.load(sys.stdin).get("tool_input",{}).get("command",""))' 2>/dev/null)" \
  || cmd="$input"   # no python3: match on the raw JSON rather than skipping the checks
case "$cmd" in *"git commit"*|*"git -c "*" commit"*) ;; *) exit 0 ;; esac
root="${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel 2>/dev/null)}"
out="$("$root/scripts/check.sh" 2>&1)" && exit 0
printf 'forge checks failed — fix before committing:\n%s\n' "$(printf '%s\n' "$out" | grep -E '^FAIL|FAILED' | head -20)" >&2
exit 2
