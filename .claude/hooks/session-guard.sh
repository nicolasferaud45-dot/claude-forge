#!/usr/bin/env bash
# PO kit — UserPromptSubmit hook. Every message re-sends the whole conversation, so a long session
# costs more on each turn. When the context passes a threshold, tell Claude to propose (once) saving
# notes.md and starting a fresh session. Costs no tokens below the threshold; never blocks (exit 0).
#   FORGE_SESSION_GUARD_TOKENS   first warning (default 100000); again every further half of it.
#   FORGE_SESSION_GUARD_TOKENS=0 turns the guard off.
input="$(cat)"
command -v python3 >/dev/null || exit 0
printf '%s' "$input" | python3 -I -c '
import json, os, sys, tempfile
try:
    d = json.load(sys.stdin)
except Exception:
    sys.exit(0)
limit = int(os.environ.get("FORGE_SESSION_GUARD_TOKENS", "100000") or 0)
path, sid = d.get("transcript_path") or "", d.get("session_id") or "session"
if limit <= 0 or not os.path.isfile(path):
    sys.exit(0)
with open(path, "rb") as f:                      # the latest usage is near the end: read the tail only
    f.seek(max(0, os.path.getsize(path) - 2_000_000))
    lines = f.read().decode("utf-8", "replace").splitlines()
used = 0
for line in reversed(lines):
    try:
        e = json.loads(line)
    except Exception:
        continue
    u = (e.get("message") or {}).get("usage") if e.get("type") == "assistant" and not e.get("isSidechain") else None
    if u:
        used = sum(u.get(k) or 0 for k in ("input_tokens", "cache_creation_input_tokens", "cache_read_input_tokens"))
        break
if used < limit:
    sys.exit(0)
step = max(limit // 2, 1)
level = 1 + (used - limit) // step               # warn once per level crossed, not on every prompt
state = os.path.join(tempfile.gettempdir(), "forge-session-guard-" + "".join(c for c in sid if c.isalnum() or c == "-"))
try:
    seen = int(open(state).read().strip() or 0)
except Exception:
    seen = 0
if level <= seen:
    sys.exit(0)
open(state, "w").write(str(level))
msg = (f"Session guard: the conversation is about {used // 1000}k tokens and every message re-sends all of it. "
       "Answer the user first, then propose once, in one line: update notes.md (done, next step, open questions), "
       "commit, then /clear and /resume-story <KEY> to continue in a fresh session. Never block the user.")
print(json.dumps({"hookSpecificOutput": {"hookEventName": "UserPromptSubmit", "additionalContext": msg}}))
'
exit 0
