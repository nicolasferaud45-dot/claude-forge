#!/usr/bin/env bash
# Usage: ./install.sh [--no-fable] [--po]            -> global install (~/.claude), all projects
#        ./install.sh [--no-fable] [--po] <project>  -> project install (<project>/.claude)
# --no-fable: architect & judge installed on Opus (effort xhigh) for plans without Fable access.
#             Without it, /forge still falls back to Opus automatically at runtime if Fable is unavailable.
# --neos:     also install the neos-story and neos-epic skills with the NEOS playbooks (developers: /forge then
#             reviews UI against the NEOS UX playbook and reads stories written with it).
# --po:       --neos + the product-owner kit: /nouvelle-story, /reprendre, /fin-story, /revue-ux,
#             /nouvel-epic, /question-dev;
#             on a project install, also CLAUDE.md, CONTEXT.md, the stories/ layout and a read-only
#             source/ folder (existing files are never overwritten).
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
    sed -E -e "s#\`(references|examples)/#\`$kit/\1/#g" \
           -e "s#\.\./neos-story/#$DEST/neos-story/#g" \
           -e "s#(^|[^/A-Za-z-])((story|analysis|epic|questions)-template\.md)#\1$kit/\2#g" \
      "$SRC/skills/$name/SKILL.md" > "$DEST/commands/$name.md"
    echo "neos: skills/ read-only -> $name installed as command: $DEST/commands/$name.md (files in $kit)"
  fi
}
if [ "$NEOS" = 1 ]; then
  mkdir -p "$DEST/commands"
  install_neos_skill neos-story
  install_neos_skill neos-epic
  cp "$SRC"/agents/neos-*.md "$DEST/agents/"
  echo "neos: neos-code-scout agent -> $DEST/agents/"
fi

if [ "$PO" = 1 ]; then
  cp "$SRC"/commands/nouvelle-story.md "$SRC"/commands/reprendre.md "$SRC"/commands/fin-story.md "$SRC"/commands/revue-ux.md "$SRC"/commands/nouvel-epic.md "$SRC"/commands/question-dev.md "$DEST/commands/"
  echo "po: /nouvelle-story /reprendre /fin-story /revue-ux /nouvel-epic /question-dev -> $DEST/commands/"
  if [ -n "$PROJECT" ]; then
    for f in CLAUDE.md CONTEXT.md; do
      if [ ! -e "$PROJECT/$f" ]; then
        cp "$ROOT/templates/po-project/$f" "$PROJECT/$f"; echo "po: $f -> $PROJECT/$f"
      else
        echo "po: $PROJECT/$f exists, left untouched — merge templates/po-project/$f by hand"
      fi
    done
    for d in stories epics decisions workflows; do
      mkdir -p "$PROJECT/$d"; [ -n "$(ls -A "$PROJECT/$d")" ] || touch "$PROJECT/$d/.gitkeep"
    done
    echo "po: stories/ epics/ decisions/ workflows/ ready in $PROJECT"
    # Application code is cloned under source/ to be read, never committed here.
    touch "$PROJECT/.gitignore"
    grep -qxF 'source/' "$PROJECT/.gitignore" || { echo 'source/' >> "$PROJECT/.gitignore"; echo "po: source/ added to $PROJECT/.gitignore"; }
  fi
fi

# Project install: keep agents out of token-heavy noise (and secrets). Never overwrite existing settings.
if [ -n "$PROJECT" ]; then
  if [ ! -e "$DEST/settings.json" ]; then
    cat > "$DEST/settings.json" <<'JSON'
{
  "permissions": {
    "deny": [
      "Read(./node_modules/**)", "Read(./dist/**)", "Read(./build/**)", "Read(./coverage/**)",
      "Read(./.next/**)", "Read(./.venv/**)", "Read(./**/__pycache__/**)",
      "Read(./package-lock.json)", "Read(./pnpm-lock.yaml)", "Read(./yarn.lock)", "Read(./poetry.lock)",
      "Read(./**/*.min.js)", "Read(./**/*.map)",
      "Read(./**/target/**)", "Read(./**/.gradle/**)", "Read(./**/*.class)", "Read(./**/*.jar)", "Read(./**/*.war)",
      "Read(./.env)", "Read(./.env.*)"PO_DENY
    ]
  }
}
JSON
    if [ "$PO" = 1 ]; then PO_DENY=',\n      "Edit(./source/**)", "Write(./source/**)", "NotebookEdit(./source/**)"'; else PO_DENY=''; fi
    sed -i.bak "s#PO_DENY#${PO_DENY}#" "$DEST/settings.json" && rm -f "$DEST/settings.json.bak"
    [ "$PO" = 1 ] && echo "po: source/ is read-only for Claude (Edit/Write denied in $DEST/settings.json)"
    echo "token guard -> $DEST/settings.json (denies reads of build output, lockfiles, .env)"
  else
    echo "note: $DEST/settings.json exists, left untouched — see README 'Token guard' to add deny rules"
    [ "$PO" = 1 ] && echo "po: add to permissions.deny by hand: \"Edit(./source/**)\", \"Write(./source/**)\", \"NotebookEdit(./source/**)\""
  fi
fi
echo "forge installed in $DEST — run: claude, then /forge <your task>"
[ "$PO" = 1 ] && echo "po kit ready — run: claude, then /nouvelle-story <title> or /reprendre <KEY>"
exit 0
