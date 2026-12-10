# Tokens

Most of a multi-agent run's cost is subagents re-reading the same code and the orchestrator re-reading their output. These rules are in the skill and repeated in every agent's Context budget section.

## Context pack

`scout.md` is the one shared map of the task: commands, relevant files with line ranges, conventions, paths not to read. Every later agent reads it first instead of exploring the repo again.

That is why the scout's report format asks for `path:start-end` ranges and a Do not read list. A vague scout report makes every downstream agent pay for its own search.

## Prompt cache

Agent definitions are static system prompts and get prompt-cached, so they must not change during a run. The orchestrator builds every agent prompt from one template: stable fields first, variable ones last.

The template is RUN, the files to read first, mode, iteration, input paths. Re-reviews and fix rounds then share a long identical prefix. Prompts carry file paths, never pasted outputs, diffs or logs.

## Snapshots

The orchestrator records the working tree as git tree ids, using a temporary index inside `.git/`. This touches neither the user's index nor history, and makes cheap delta diffs possible.

`snap` sets `GIT_INDEX_FILE` to `$(git rev-parse --git-dir)/forge-index`, then runs `git add -A` and `git write-tree`. The index used to live in `$RUN/`, but then the snapshot captured its own index file whenever `.forge/` was not gitignored, so it moved into `.git/`. Tree 0 is taken at setup and includes uncommitted state. `diff-i.patch` holds the full change, and `delta-i.patch` the change since the previous review. The judge's check-log reuse is keyed on the same tree id. Outside git, a file list replaces the patches.

## Quiet output

Long command output goes to `$RUN/logs/`, and agents read the exit code plus a tail or a grep. The orchestrator decides loops from verdict lines only, read with `jq` or `head`.

Agents never read lockfiles, build output, coverage, minified files or more than 20 lines of seed data. A project install also enforces this with deny rules (see [[install#Token guard]]).

## PO sessions

A product owner's session is one long Opus conversation, and every message re-sends all of it; the PO reported burning a session's quota in minutes, so the kit caps the usual multipliers.

Code search stays on Opus (the PO kept recall over cost) but each skill caps parallel `neos-code-scout` calls per message: 3 for a story, one area-level call to frame an epic, 4 for a deep epic impact pass, which groups its eight impact families, each scout stopping near 15 tool calls. The UX playbook is read in part for stories without UI, examples only for a first story, and mockup screenshots are taken once after the last edit, not read back. Resuming or measuring a ticket reads only Part 1 (up to `## For developers`) of the tickets it depends on, and `/measure-story` only the decisions whose title touches it. The *Token discipline* section of `templates/po-project/CLAUDE.md` adds the general agentic rules: read by line range, edit rather than rewrite, batch independent calls, stop after two failed attempts.

## Session guard

[[.claude/hooks/session-guard.sh]] runs on every prompt, reads the context size from the transcript's last usage record and, past `FORGE_SESSION_GUARD_TOKENS` (default 100000), has Claude propose `notes.md`, commit, `/clear` and `/resume-story`.

It warns once per level, then again every further half threshold, keyed on the session id, so it costs nothing below the threshold and never blocks. Context size is input plus cache-read plus cache-creation tokens of the last main-thread assistant message; sidechain (subagent) records are ignored.

## Documents and index

Two things used to load many files into a PO session at once: a batch of documents handed over, and listing stories at session start by opening each one. Both now go through a table instead.

A folder, archive or export is inventoried first (`find`, `wc -l`, first heading), then read by `neos-doc-scout` (`.claude/agents/neos-doc-scout.md`), which returns one row per document; the session opens in full only what matters. `INDEX.md`, built by [[.claude/skills/neos-story/scripts/story_metrics.py#write_index]] in the llms.txt style (one linked line per story, bug and epic with status, open questions, dependencies and next step), is what session start reads. The `story-metrics.sh` hook rebuilds it at SessionStart and after every save, rewriting only on change; it is git-ignored, so branches never conflict on it.

## Model switch

The prompt cache belongs to one model: a main-session command that sets `model:` re-reads the whole conversation uncached. Only `context: fork` commands set a model, enforced by `scripts/check.sh`.

`/resume-story` and `/guide` used to run on Sonnet to save money. Mid-session on an 80k-token conversation that cost about $0.16 on Sonnet 5.5, against $0.016 for the cached read on Opus 5.5 (prices from the claude-api skill, November 2026). Effort overrides in skill frontmatter (`effort: high`) were kept. Whether they break the cache in Claude Code is unverified.

