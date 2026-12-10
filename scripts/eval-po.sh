#!/usr/bin/env bash
# Behaviour evals for the PO kit (epic flow). Each case runs `claude -p` in a throwaway --po workspace built
# from evals/po/fixture, then evals/po/grade.py checks objective assertions on the files it wrote.
#   scripts/eval-po.sh                 all cases          scripts/eval-po.sh <case> ...   some cases
#   --baseline                         same prompts without the kit (vanilla Claude), to see what the kit adds
# Costs real tokens (one Opus session per case, a few minutes each; each case prints its cost and turns). Results: $EVAL_OUT (default: a temp dir).
set -uo pipefail
cd "$(dirname "$0")/.."
REPO=$PWD SPEC=$PWD/evals/po/evals.json BASE=0 CASES=()
for a in "$@"; do [ "$a" = --baseline ] && BASE=1 || CASES+=("$a"); done
[ ${#CASES[@]} -gt 0 ] || mapfile -t CASES < <(python3 -c 'import json,sys; [print(c["name"]) for c in json.load(open(sys.argv[1]))["evals"]]' "$SPEC")
OUT=${EVAL_OUT:-$(mktemp -d)}; mkdir -p "$OUT"; CLAUDE=${CLAUDE_BIN:-claude}
METRICS=$REPO/.claude/skills/neos-story/scripts/story_metrics.py
for c in "${CASES[@]}"; do
  W="$OUT/$c$([ $BASE = 1 ] && echo -baseline)"; rm -rf "$W"; cp -r evals/po/fixture "$W"
  ( cd "$W" && git init -q && git add -A && git -c user.email=eval@local -c user.name=eval commit -qm fixture )
  prompt=$(python3 -c 'import json,sys; print(next(c["prompt"] for c in json.load(open(sys.argv[1]))["evals"] if c["name"]==sys.argv[2]))' "$SPEC" "$c")
  if [ $BASE = 1 ]; then
    prompt=$(sed -E 's#^/new-epic#Frame an epic in epics/<KEY>-<slug>/epic.md:#; s#^/check-proposal#Check the developer proposal against the epic, write proposal-review.md and record measures in metrics.csv, for#' <<<"$prompt")
  else
    ./install.sh --po --lang en "$W" >/dev/null || { echo "install failed for $c"; continue; }
  fi
  echo "running $c ..."
  ( cd "$W" && timeout 1200 "$CLAUDE" -p "$prompt" --dangerously-skip-permissions --output-format json > "$W/run.json" 2>"$W/stderr.txt" )
  python3 -c 'import json,sys; r=json.load(open(sys.argv[1])); open(sys.argv[2],"w").write(r.get("result") or ""); print("  cost $%.2f, %d turns, %ds" % (r.get("total_cost_usd") or 0, r.get("num_turns") or 0, (r.get("duration_ms") or 0)//1000))' "$W/run.json" "$W/transcript.txt" 2>/dev/null || echo "  (no JSON result: see $W/stderr.txt)"
  python3 -I evals/po/grade.py "$SPEC" "$c" "$W" "$METRICS" > "$W/grading.json"
  python3 -c 'import json,sys; g=json.load(open(sys.argv[1])); print(g["case"] + ": " + str(g["passed"]) + "/" + str(g["total"])); [print("  FAIL", e["text"], "->", e["evidence"]) for e in g["expectations"] if not e["passed"]]' "$W/grading.json"
done
echo "workspaces, transcripts and grading.json: $OUT"
