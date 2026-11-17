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
