# Working on claude-forge

This repository is the source of the forge pipeline and of the NEOS product-owner kit. Every change
here is applied by `install.sh` to real projects, so it is held to these rules **without being asked**.

## On every change — before calling it done

1. **Efficiency review** of what you touched:
   - Model and effort fit the job (table in `.claude/skills/forge/SKILL.md` → *Model & effort routing*):
     mechanical work on haiku/sonnet, judgment on opus, Fable only where depth pays (M/L design, final gate).
     Never trade recall for cost where a miss is expensive (impact analysis, security, final gate).
   - Code exploration never happens in a main session: it goes to a read-only agent
     (`forge-scout` in the pipeline, `neos-code-scout` for the PO) that returns rows, not files; a batch of
     documents goes to `neos-doc-scout` the same way.
   - Agents get **paths, not contents**; outputs are verdicts or rows, not reports; long command
     output goes to files.
   - New files read on every use (skills, templates, CLAUDE.md) stay within the size budgets in
     `scripts/check.sh`; a reference read "always" must be needed always.
2. **Consistency review**: the same rule must read the same in README, `templates/po-project/CLAUDE.md`,
   skills, commands, agents and the code map. Grep for the old wording and update every copy.
3. **Defaults, not a cage.** The kit must never make Claude less capable than vanilla Claude: every PO rule
   is a default the user's explicit request overrides. Hard limits only where the user chose them
   (`source/` read-only) or for safety. A new rule that would refuse or water down a plain request is a bug.
4. **Role boundaries** hold: by default the PO kit does not implement; PO directions are typically at data
   model and architecture level (code-level only when the PO asks, as a hint), always labelled non-binding —
   the developer decides; ACs stay outcomes;
   reviewers never edit; the tester never touches production code.
5. **Run `scripts/check.sh`** — a hook also runs it on `git commit` and blocks on failure. Add a check
   there when you introduce a new invariant.
6. **Update the code map** (`.sbxw-artifacts/codemap/`) and keep its checker clean.
7. **Branch + PR**, never a direct commit on `main`. The PR body lists what the efficiency and
   consistency reviews found, and what was not tested for real.

## Facts verified in the Claude Code docs (Nov 2026)

- Subagent frontmatter: `model` (haiku/sonnet/opus/fable/full id/inherit), `effort` (low…max),
  `tools`, `disallowedTools`. The Agent call can override `model` (alias only) and `effort`.
- Skill/command frontmatter `model` and `effort` apply **to the current turn only**.
- The built-in Explore agent runs on the session's model — use a dedicated agent to keep search out of the
  main context and to control its model (`neos-code-scout` is on Opus on purpose: recall over cost).
- `permissions.deny` blocks in every mode, `bypassPermissions` included; a single-segment pattern
  like `node_modules/**` matches at any depth. It does not stop a script that opens files itself, nor
  Bash writes: read-only agents that keep Bash (scouts, reviewers) are read-only **by prompt**; the hard
  guarantee for `source/` is a read-only repository token.
- Opus 5.5 at `medium` matches Opus 5 at `high`; 5.5 models default to `medium`.
- The prompt cache is per model (claude-api skill, Nov 2026): Opus 5.5 cache reads $0.20/MTok vs $4 input,
  Sonnet 5.5 $2 input. A command `model:` override in the main session re-reads the whole conversation
  uncached on the other model, so only `context: fork` commands set a model (`scripts/check.sh` enforces it).
