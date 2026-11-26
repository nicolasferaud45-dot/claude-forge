#!/usr/bin/env bash
# Usage: ./install.sh [--no-fable] [--po]            -> global install (~/.claude), all projects
#        ./install.sh [--no-fable] [--po] <project>  -> project install (<project>/.claude)
# --no-fable: architect & judge installed on Opus (effort xhigh) for plans without Fable access.
#             Without it, /forge still falls back to Opus automatically at runtime if Fable is unavailable.
# --neos:     developers on NEOS: install the NEOS UX playbook for forge-ux (stories need no skill:
#             /forge reads the attached story.md as is).
# --po:       --neos + the product-owner kit: neos-story, neos-epic, neos-code-scout, neos-doc-scout,
#             story-metrics hook (measures + INDEX.md), session-guard hook,
#             /nouvelle-story /technical-story /reprendre /fin-story /revue-ux /nouvel-epic /question-dev /nouveau-bug
#             /mesure-story /resultat-story /bilan-mesures /verifier-livraison, neos-delivery-check;
#             on a project install, also CLAUDE.md, CONTEXT.md, the stories/ bugs/ epics/ layout, and a
#             git-ignored source/ folder that Claude cannot edit (existing files are never overwritten).
set -euo pipefail
NO_FABLE=0; PO=0; NEOS=0; PROJECT=""
for arg in "$@"; do
  case "$arg" in
    --no-fable) NO_FABLE=1 ;;
    --po) PO=1; NEOS=1 ;;
    --neos) NEOS=1 ;;
    -*) echo "unknown option: $arg" >&2; exit 2 ;;
    *) PROJECT="$arg" ;;
  esac
done
ROOT="$(cd "$(dirname "$0")" && pwd)"
SRC="$ROOT/.claude"
DEST="${PROJECT:+$PROJECT/.claude}"; DEST="${DEST:-$HOME/.claude}"
mkdir -p "$DEST/agents"
cp "$SRC"/agents/forge-*.md "$DEST/agents/"
if [ "$NO_FABLE" = 1 ]; then
  for a in forge-architect forge-judge; do
    sed -i.bak -e 's/^model: fable$/model: opus/' -e 's/^effort: high$/effort: xhigh/' "$DEST/agents/$a.md" && rm -f "$DEST/agents/$a.md.bak"
  done
  echo "--no-fable: architect & judge -> opus (xhigh)"
fi

# Skills: as a skill if skills/ is writable, else as a slash command (same /<name> usage).
skills_writable() { mkdir -p "$DEST/skills/$1" 2>/dev/null && [ -w "$DEST/skills/$1" ]; }

# Change risk script: run by the orchestrator before the judge, and by the PO's /verifier-livraison.
mkdir -p "$DEST/forge" && cp "$SRC/skills/forge/change_risk.py" "$DEST/forge/change_risk.py"
echo "change risk script -> $DEST/forge/change_risk.py (recette plan sized by risk)"

if skills_writable forge; then
  cp "$SRC/skills/forge/SKILL.md" "$DEST/skills/forge/SKILL.md"
  echo "orchestrator -> $DEST/skills/forge/SKILL.md"
else
  mkdir -p "$DEST/commands"
  cp "$SRC/skills/forge/SKILL.md" "$DEST/commands/forge.md"
  echo "skills/ read-only -> orchestrator installed as command: $DEST/commands/forge.md"
fi

# NEOS skills. Fallback when skills/ is read-only: the skill becomes a command, its supporting files
# live outside commands/ (every .md there becomes a command) and its relative paths become absolute.
install_neos_skill() {
  local name="$1"
  if skills_writable "$name"; then
    cp -R "$SRC/skills/$name/." "$DEST/skills/$name/"
    echo "neos: $name skill -> $DEST/skills/$name/"
  else
    local kit="$DEST/$name"
    mkdir -p "$kit"
    cp -R "$SRC/skills/$name/." "$kit/"
    sed -E -e "s#\`(references|examples|scripts)/#\`$kit/\1/#g" \
           -e "s#\.\./neos-story/#$DEST/neos-story/#g" \
           -e "s#(^|[^/A-Za-z-])((story|analysis|epic|questions|bug)-template\.md)#\1$kit/\2#g" \
      "$SRC/skills/$name/SKILL.md" > "$DEST/commands/$name.md"
    echo "neos: skills/ read-only -> $name installed as command: $DEST/commands/$name.md (files in $kit)"
  fi
}
if [ "$NEOS" = 1 ]; then
  # Developers need only the UX playbook (forge-ux applies it); the PO skills would load their
  # descriptions into every developer session for nothing.
  mkdir -p "$DEST/forge"
  cp "$SRC/skills/neos-story/references/ux-playbook.md" "$DEST/forge/ux-playbook.md"
  echo "neos: NEOS UX playbook -> $DEST/forge/ux-playbook.md (applied by forge-ux)"
fi
if [ "$PO" = 1 ]; then
  mkdir -p "$DEST/commands"
  install_neos_skill neos-story
  install_neos_skill neos-epic
  cp "$SRC"/agents/neos-*.md "$DEST/agents/"
  echo "po: neos-code-scout and neos-doc-scout agents -> $DEST/agents/"
  mkdir -p "$DEST/hooks" && cp "$SRC/hooks/story-metrics.sh" "$SRC/hooks/session-guard.sh" "$DEST/hooks/" \
    && chmod +x "$DEST/hooks/story-metrics.sh" "$DEST/hooks/session-guard.sh"
  echo "po: story-metrics hook -> $DEST/hooks/ (automatic measures when a story is saved)"
  echo "po: session-guard hook -> $DEST/hooks/ (proposes a fresh session past ~100k tokens of context)"
fi

if [ "$PO" = 1 ]; then
  cp "$SRC"/commands/nouvelle-story.md "$SRC"/commands/reprendre.md "$SRC"/commands/fin-story.md "$SRC"/commands/revue-ux.md "$SRC"/commands/nouvel-epic.md "$SRC"/commands/question-dev.md \
     "$SRC"/commands/mesure-story.md "$SRC"/commands/resultat-story.md "$SRC"/commands/bilan-mesures.md \
     "$SRC"/commands/nouveau-bug.md "$SRC"/commands/technical-story.md "$SRC"/commands/verifier-livraison.md "$DEST/commands/"
  if [ -z "$PROJECT" ]; then
    echo "po: global install — source/ read-only rules come with a project install (./install.sh --po <project>)"
    if command -v python3 >/dev/null; then
      python3 - "$DEST/settings.json" <<'PY' && echo "po: story-metrics and session-guard hooks registered in $DEST/settings.json"
import json, os, sys
p = sys.argv[1]
s = json.load(open(p, encoding="utf-8")) if os.path.exists(p) else {}
for event, matcher, name in [("PostToolUse", "Edit|Write|MultiEdit", "story-metrics"), ("SessionStart", None, "story-metrics"), ("UserPromptSubmit", None, "session-guard")]:
    cmd = '"$HOME"/.claude/hooks/' + name + '.sh'
    hooks = s.setdefault("hooks", {}).setdefault(event, [])
    if not any(h.get("command") == cmd for e in hooks for h in e.get("hooks", [])):
        entry = {"hooks": [{"type": "command", "command": cmd}]}
        if matcher: entry = {"matcher": matcher, **entry}
        hooks.append(entry)
with open(p, "w", encoding="utf-8") as f:
    json.dump(s, f, indent=2); f.write("\n")
PY
    fi
  fi
  echo "po: /nouvelle-story /reprendre /fin-story /revue-ux /nouvel-epic /question-dev /mesure-story /resultat-story /bilan-mesures /nouveau-bug /technical-story /verifier-livraison -> $DEST/commands/"
  if [ -n "$PROJECT" ]; then
    for f in CLAUDE.md CONTEXT.md; do
      if [ ! -e "$PROJECT/$f" ]; then
        cp "$ROOT/templates/po-project/$f" "$PROJECT/$f"; echo "po: $f -> $PROJECT/$f"
      else
        if [ "$f" = CLAUDE.md ] && ! grep -qF "$(sed -n 2p "$ROOT/templates/po-project/CLAUDE.md")" "$PROJECT/$f"; then
          echo "po: ⚠ $PROJECT/CLAUDE.md is from an older kit version and now contradicts the skills."
          echo "    Ask Claude: \"Merge $ROOT/templates/po-project/CLAUDE.md into CLAUDE.md, keeping my own rules\""
        else
          echo "po: $PROJECT/$f exists, left untouched — merge templates/po-project/$f by hand if needed"
        fi
      fi
    done
    for d in stories bugs epics decisions workflows; do
      mkdir -p "$PROJECT/$d"; [ -n "$(ls -A "$PROJECT/$d")" ] || touch "$PROJECT/$d/.gitkeep"
    done
    echo "po: stories/ bugs/ epics/ decisions/ workflows/ ready in $PROJECT"
    # Application code is cloned under source/ to be read, never committed here.
    touch "$PROJECT/.gitignore"
    grep -qxF 'source/' "$PROJECT/.gitignore" || { echo 'source/' >> "$PROJECT/.gitignore"; echo "po: source/ added to $PROJECT/.gitignore"; }
    # INDEX.md is rebuilt by the story-metrics hook at every session start and save: never committed, never in conflict.
    grep -qxF 'INDEX.md' "$PROJECT/.gitignore" || { echo 'INDEX.md' >> "$PROJECT/.gitignore"; echo "po: INDEX.md (generated) added to $PROJECT/.gitignore"; }
    touch "$PROJECT/.gitattributes"
    grep -qxF 'metrics.csv merge=union' "$PROJECT/.gitattributes" || { echo 'metrics.csv merge=union' >> "$PROJECT/.gitattributes"; echo "po: metrics.csv merges without conflicts (.gitattributes)"; }
    mkdir -p "$PROJECT/source"; echo "po: source/ ready — clone application repos there, read-only (see README)"
    [ -d "$PROJECT/.git" ] || echo "po: $PROJECT is not a git repository yet — run: git -C $PROJECT init && git -C $PROJECT add -A && git -C $PROJECT commit -m init (stories need git)"
  fi
fi

# Project install: keep agents out of token-heavy noise (and secrets). Never overwrite existing settings.
if [ -n "$PROJECT" ]; then
  if [ ! -e "$DEST/settings.json" ]; then
    # Built without sed so it works with GNU and BSD (macOS) tools alike.
    PO_RULES=''; PO_HOOKS=''
    [ "$PO" = 1 ] && PO_RULES=',
      "Edit(./source/**)", "Write(./source/**)", "NotebookEdit(./source/**)"'
    [ "$PO" = 1 ] && PO_HOOKS=',
  "hooks": {
    "PostToolUse": [
      { "matcher": "Edit|Write|MultiEdit",
        "hooks": [ { "type": "command", "command": "\"$CLAUDE_PROJECT_DIR\"/.claude/hooks/story-metrics.sh" } ] }
    ],
    "SessionStart": [
      { "hooks": [ { "type": "command", "command": "\"$CLAUDE_PROJECT_DIR\"/.claude/hooks/story-metrics.sh" } ] }
    ],
    "UserPromptSubmit": [
      { "hooks": [ { "type": "command", "command": "\"$CLAUDE_PROJECT_DIR\"/.claude/hooks/session-guard.sh" } ] }
    ]
  }'
    cat > "$DEST/settings.json" <<JSON
{
  "permissions": {
    "deny": [
      "Read(./node_modules/**)", "Read(./dist/**)", "Read(./build/**)", "Read(./coverage/**)",
      "Read(./.next/**)", "Read(./.venv/**)", "Read(./**/__pycache__/**)",
      "Read(./package-lock.json)", "Read(./pnpm-lock.yaml)", "Read(./yarn.lock)", "Read(./poetry.lock)",
      "Read(./**/*.min.js)", "Read(./**/*.map)",
      "Read(./**/target/**)", "Read(./**/.gradle/**)", "Read(./**/*.class)", "Read(./**/*.jar)", "Read(./**/*.war)",
      "Read(./.env)", "Read(./.env.*)"${PO_RULES}
    ]
  }${PO_HOOKS}
}
JSON
    [ "$PO" = 1 ] && echo "po: source/ is read-only for Claude (Edit/Write denied in $DEST/settings.json)"
    echo "token guard -> $DEST/settings.json (denies reads of build output, lockfiles, .env)"
  else
    echo "note: $DEST/settings.json exists, left untouched — see README 'Token guard' to add deny rules"
    if [ "$PO" = 1 ] && command -v python3 >/dev/null; then
      # Add (never remove) the PO kit's deny rules and measures hook to the existing settings.
      python3 - "$DEST/settings.json" <<'PY' || echo "po: could not update settings.json (invalid JSON?) — add the source/ deny rules and the story-metrics hook by hand (README 'Mesures')"
import json, sys
p = sys.argv[1]
with open(p, encoding="utf-8") as f:
    s = json.load(f)
added = []
deny = s.setdefault("permissions", {}).setdefault("deny", [])
for r in ["Edit(./source/**)", "Write(./source/**)", "NotebookEdit(./source/**)"]:
    if r not in deny:
        deny.append(r); added.append(r)
for event, matcher, name in [("PostToolUse", "Edit|Write|MultiEdit", "story-metrics"), ("SessionStart", None, "story-metrics"), ("UserPromptSubmit", None, "session-guard")]:
    cmd = '"$CLAUDE_PROJECT_DIR"/.claude/hooks/' + name + '.sh'
    hooks = s.setdefault("hooks", {}).setdefault(event, [])
    if not any(h.get("command") == cmd for e in hooks for h in e.get("hooks", [])):
        entry = {"hooks": [{"type": "command", "command": cmd}]}
        if matcher: entry = {"matcher": matcher, **entry}
        hooks.append(entry); added.append(f"{name} hook ({event})")
with open(p, "w", encoding="utf-8") as f:
    json.dump(s, f, indent=2); f.write("\n")
print("po: settings.json updated — added: " + ", ".join(added) if added else "po: settings.json already has the PO rules and hook")
PY
    elif [ "$PO" = 1 ]; then
      echo "po: python3 missing — add the source/ deny rules and the story-metrics hook to $DEST/settings.json by hand (README 'Mesures')"
    fi
  fi
fi
echo "forge installed in $DEST — run: claude, then /forge <your task>"
[ "$PO" = 1 ] && echo "po kit ready — run: claude, then /nouvelle-story <title> or /reprendre <KEY>"
exit 0
