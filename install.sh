#!/usr/bin/env bash
# Usage: ./install.sh [--no-fable]            -> global install (~/.claude), all projects
#        ./install.sh [--no-fable] <project>  -> project install (<project>/.claude)
# --no-fable: architect & judge installed on Opus (effort xhigh) for plans without Fable access.
# Without it, /forge still falls back to Opus automatically at runtime if Fable is unavailable.
set -euo pipefail
NO_FABLE=0; if [ "${1:-}" = "--no-fable" ]; then NO_FABLE=1; shift; fi
SRC="$(cd "$(dirname "$0")" && pwd)/.claude"
DEST="${1:+$1/.claude}"; DEST="${DEST:-$HOME/.claude}"
mkdir -p "$DEST/agents"
cp "$SRC"/agents/forge-*.md "$DEST/agents/"
if [ "$NO_FABLE" = 1 ]; then
  for a in forge-architect forge-judge; do
    sed -i.bak -e 's/^model: fable$/model: opus/' -e 's/^effort: high$/effort: xhigh/' "$DEST/agents/$a.md" && rm -f "$DEST/agents/$a.md.bak"
  done
  echo "--no-fable: architect & judge -> opus (xhigh)"
fi
# Orchestrator: as a skill if skills/ is writable, else as a slash command (same /forge usage)
if mkdir -p "$DEST/skills/forge" 2>/dev/null && [ -w "$DEST/skills/forge" ]; then
  cp "$SRC/skills/forge/SKILL.md" "$DEST/skills/forge/SKILL.md"
  echo "orchestrator -> $DEST/skills/forge/SKILL.md"
else
  mkdir -p "$DEST/commands"
  cp "$SRC/skills/forge/SKILL.md" "$DEST/commands/forge.md"
  echo "skills/ read-only -> orchestrator installed as command: $DEST/commands/forge.md"
fi
# Project install: keep agents out of token-heavy noise (and secrets). Never overwrite existing settings.
if [ -n "${1:-}" ]; then
  if [ ! -e "$DEST/settings.json" ]; then
    cat > "$DEST/settings.json" <<'JSON'
{
  "permissions": {
    "deny": [
      "Read(./node_modules/**)", "Read(./dist/**)", "Read(./build/**)", "Read(./coverage/**)",
      "Read(./.next/**)", "Read(./.venv/**)", "Read(./**/__pycache__/**)",
      "Read(./package-lock.json)", "Read(./pnpm-lock.yaml)", "Read(./yarn.lock)", "Read(./poetry.lock)",
      "Read(./**/*.min.js)", "Read(./**/*.map)",
      "Read(./.env)", "Read(./.env.*)"
    ]
  }
}
JSON
    echo "token guard -> $DEST/settings.json (denies reads of build output, lockfiles, .env)"
  else
    echo "note: $DEST/settings.json exists, left untouched — see README 'Token guard' to add deny rules"
  fi
fi
echo "forge installed in $DEST — run: claude, then /forge <your task>"
