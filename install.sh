#!/usr/bin/env bash
# Usage: ./install.sh [--no-fable] [--po]            -> global install (~/.claude), all projects
#        ./install.sh [--no-fable] [--po] <project>  -> project install (<project>/.claude)
# --no-fable: architect & judge installed on Opus (effort xhigh) for plans without Fable access.
#             Without it, /forge still falls back to Opus automatically at runtime if Fable is unavailable.
# --neos:     developers on NEOS: install the NEOS UX playbook for forge-ux (stories need no skill:
#             /forge reads the attached story.md as is).
# --po:       --neos + the product-owner kit: neos-story, neos-epic, neos-code-scout, neos-doc-scout,
#             story-metrics hook (measures + INDEX.md), session-guard hook,
#             PO commands (new story, resume, end, tech story, bug, epic, UX review, measures, delivery check,
#             guide) in ONE language, neos-delivery-check, a session-start guide;
#             on a project install, also CLAUDE.md, CONTEXT.md, the stories/ bugs/ epics/ layout, and a
#             git-ignored source/ folder that Claude cannot edit (existing files are never overwritten).
# --lang fr|en|es: language of the PO commands (/nouvelle-story, /new-story, /nueva-historia…). Only that
#             language is installed, and every command mention in the kit is rewritten to it. Default: the
#             language of the previous install, else asked when run in a terminal, else fr.
set -euo pipefail
NO_FABLE=0; PO=0; NEOS=0; PROJECT=""; LANG_PO=""
while [ $# -gt 0 ]; do
  case "$1" in
    --no-fable) NO_FABLE=1 ;;
    --po) PO=1; NEOS=1 ;;
    --neos) NEOS=1 ;;
    --lang=*) LANG_PO="${1#--lang=}" ;;
    --lang) [ $# -ge 2 ] || { echo "--lang needs fr, en or es" >&2; exit 2; }; LANG_PO="$2"; shift ;;
    -*) echo "unknown option: $1" >&2; exit 2 ;;
    *) PROJECT="$1" ;;
  esac
  shift
done
case "$LANG_PO" in ""|fr|en|es) ;; *) echo "--lang must be fr, en or es" >&2; exit 2 ;; esac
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

# Change risk script: run by the orchestrator before the judge, and by the PO's /check-delivery.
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
  mkdir -p "$DEST/hooks" && cp "$SRC/hooks/story-metrics.sh" "$SRC/hooks/session-guard.sh" "$SRC/hooks/po-guide.py" "$DEST/hooks/" \
    && chmod +x "$DEST/hooks/story-metrics.sh" "$DEST/hooks/session-guard.sh"
  echo "po: story-metrics hook -> $DEST/hooks/ (automatic measures when a story is saved)"
  echo "po: guide -> $DEST/hooks/po-guide.py (shown at startup, after /clear and on resume)"
  echo "po: session-guard hook -> $DEST/hooks/ (proposes a fresh session past ~100k tokens of context)"
fi

if [ "$PO" = 1 ]; then
  # Language: --lang, else the previous install's, else ask in a terminal, else fr.
  [ -n "$LANG_PO" ] || LANG_PO="$(cat "$DEST/forge/lang" 2>/dev/null || true)"
  if [ -z "$LANG_PO" ] && [ -t 0 ]; then
    read -r -p "PO commands language / langue des commandes / idioma de los comandos [fr/en/es] (fr): " LANG_PO || true
  fi
  case "$LANG_PO" in fr|en|es) ;; *) LANG_PO=fr ;; esac
  mkdir -p "$DEST/forge" && printf '%s\n' "$LANG_PO" > "$DEST/forge/lang"
  I18N="$SRC/i18n/commands.tsv"; NAMES="$(mktemp)"; : > "$DEST/forge/commands.tsv"
  # One sed rule per command: /<id> -> /<localized name>, never inside a longer name.
  [ "$LANG_PO" = en ] || awk -F'\t' -v l="$LANG_PO" '$1==l {print "s#/" $2 "([^A-Za-z0-9_-]|$)#/" $3 "\\1#g"}' "$I18N" > "$NAMES"
  localize() { sed -E -f "$NAMES" "$1" > "$1.tmp" && cat "$1.tmp" > "$1" && rm -f "$1.tmp"; }
  for c in "$SRC"/commands/*.md; do
    id="$(basename "$c" .md)"; name="$id"
    desc="$(sed -n 's/^description: //p' "$c" | head -1)"; hint="$(sed -n 's/^argument-hint: //p' "$c" | head -1)"
    if [ "$LANG_PO" != en ]; then
      row="$(awk -F'\t' -v l="$LANG_PO" -v i="$id" '$1==l && $2==i' "$I18N")"
      [ -n "$row" ] || { echo "po: no $LANG_PO name for /$id in $I18N" >&2; exit 1; }
      name="$(printf '%s' "$row" | cut -f3)"; hint="$(printf '%s' "$row" | cut -f4)"; desc="$(printf '%s' "$row" | cut -f5)"
      [ "$hint" != - ] || hint=""
    fi
    printf '%s\t%s\t%s\t%s\n' "$id" "$name" "${hint:--}" "$desc" >> "$DEST/forge/commands.tsv"
    awk -v d="$desc" -v h="$hint" -v id="$id" '
      NR==1 && /^---$/ {fm=1; print; next}
      fm && /^description: / {print "description: " d; next}
      fm && /^argument-hint: / {if (h != "") print "argument-hint: " h; next}
      fm && /^---$/ {fm=0; print; print "<!-- forge-po-command: " id " -->"; next}
      {print}' "$c" > "$DEST/commands/$name.md"
    localize "$DEST/commands/$name.md"
  done
  # Only one language in the / menu: remove this kit's commands in the other languages (and v9's
  # /technical-story). A file is removed only if the kit wrote it: marker, or a v9 command's content.
  keep=" $(cut -f2 "$DEST/forge/commands.tsv" | tr '\n' ' ') "
  for n in $(ls "$SRC"/commands/ | sed 's/\.md$//') $(grep -v '^#' "$I18N" | cut -f3) technical-story tech-story story-technique historia-tecnica; do
    f="$DEST/commands/$n.md"
    case "$keep" in *" $n "*) continue ;; esac
    [ -f "$f" ] && { grep -q 'forge-po-command:' "$f" || grep -qE 'neos-|story_metrics|stories/' "$f"; } && rm -f "$f" \
      && echo "po: removed /$n (other language)"
  done
  # Every mention of a command in the installed kit uses the same language.
  for f in "$DEST/skills/neos-story/SKILL.md" "$DEST/skills/neos-epic/SKILL.md" "$DEST/commands/neos-story.md" \
           "$DEST/commands/neos-epic.md" "$DEST/skills/forge/SKILL.md" "$DEST/commands/forge.md" \
           "$DEST"/agents/neos-*.md "$DEST/hooks/session-guard.sh"; do
    [ -f "$f" ] && localize "$f"
  done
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
  echo "po: commands in '$LANG_PO' -> $DEST/commands/: $(cut -f2 "$DEST/forge/commands.tsv" | sed 's#^#/#' | tr '\n' ' ')"
  if [ -n "$PROJECT" ]; then
    for f in CLAUDE.md CONTEXT.md; do
      if [ ! -e "$PROJECT/$f" ]; then
        cp "$ROOT/templates/po-project/$f" "$PROJECT/$f"; [ "$f" != CLAUDE.md ] || localize "$PROJECT/$f"; echo "po: $f -> $PROJECT/$f"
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
if [ "$PO" = 1 ]; then
  rm -f "$NAMES"
  echo "po kit ready ($LANG_PO) — run: claude, then /$(awk -F'\t' '$1=="guide"{print $2}' "$DEST/forge/commands.tsv") for the guide"
fi
exit 0
