# Pipeline

The orchestrator skill routes work to subagents and keeps all state on disk; it never writes code or reviews itself. Source: `.claude/skills/forge/SKILL.md`.

## Run directory

Each run lives in `.forge/runs/<YYYYMMDD-HHMM>-<slug>/` (written `$RUN`). Agents exchange work only through files there, never through prompt text.

Typical artifacts: `prompt.md`, `story.md` and `code-survey.md` (when a PO story is the input), `ux-playbook.md`, `scout.md`, `brief.md`, `plan.md`, `critique-<n>.md`, `build-log.md`, `findings-<dimension>-<iter>.json`, `verdict.md`, `models.txt`, `tree-<i>.txt`, `diff-<i>.patch`, `delta-<i>.patch`, `logs/`. Only `.forge/runs/` is gitignored; `.forge/lessons.md` sits outside the runs, is committed, and persists between runs and sandboxes.

## Story input

A PO story given as the prompt is copied into the run during setup, before the scout, because the scout seeds its context pack from the story's code survey.

An independent review found it had first been copied only at the analysis step, after the scout, so the PO's map was never used; `scripts/check.sh` now fails if story handling leaves setup. Open questions in the story are raised before any agent runs, and its ACs are copied verbatim as the judge's contract.

## Triage by size

The scout classifies the task S, M or L, and that size picks which phases run. The `--size` flag overrides it.

- **S**: no analyst and no architect. The orchestrator writes a 5-line brief with ACs and at most 5 steps, and the builder works from the brief. No critique, no plan gate.
- **M**: analyst, 2–3 design options, at most 1 critique round. Security review only if sensitive, UX only if `has_ui`.
- **L**: like M but up to 2 critique rounds and security always.

The table in the skill is the reference; the README repeats the agent roster.

## Phases

Scout, analysis, design loop with plan gate, build and test loop, parallel review loop, judge gate, report. Each phase is one task item in the orchestrator's tracker.

1. **Scout** writes the context pack (see [[tokens#Context pack]]).
2. **Analysis**: the analyst writes `brief.md` with numbered acceptance criteria (AC-n). These ACs are the contract the judge grades against. Blocking questions go to the user in one AskUserQuestion call.
3. **Design**: architect writes `plan.md`, critic attacks it, architect revises. The plan gate shows the user the decision and risks unless `--auto` or size S.
4. **Build and test**: see [[pipeline#Build and test loop]].
5. **Review**: see [[pipeline#Review loop]].
6. **Judge**: see [[agents#Judge]].
7. **Report**: leads with what now works, then score, AC table, loop counts, models actually used, residual risks. Never commits or pushes unless asked.

## Build and test loop

Builder and tester start in parallel and work independently: the tester writes acceptance tests from the brief, not from the code. That independence is the point of the design.

The tester runs in Mode write and must not run the suite, because the builder's code is still half-written. Running it early produced false failures, so the change was deliberate. Once both finish, the orchestrator runs the test command itself. If the suite is green, no tester call is needed. If it fails, the tester runs in Mode triage to decide test bug or code bug, then the builder fixes. At most 3 iterations.

The tester owns its acceptance-test files and the builder never edits them, which prevents edit collisions between the two parallel agents.

## Review loop

Reviewers (code, security, UX) run in parallel, and only the ones that failed are re-run. Minor and nit findings never block.

The first pass reviews the full `diff-1.patch`. Re-reviews get only the delta patch plus their previous findings and the last build-log entry (see [[tokens#Snapshots]]). If the blocking finding ids are identical across two iterations there is no progress, and the orchestrator escalates instead of looping. A finding the builder rejects twice becomes the orchestrator's call, or the user's if it is a product decision.

## Caps and escalation

Every loop has a hard cap, and hitting it means escalating to the user, never retrying. This is the main defence against runaway token spend.

Caps: design at most 2 revise rounds, build and test at most 3, review at most 3, judge rework at most 1. A malformed agent output is re-run once with the error, then escalated. An agent's claim is not evidence: before reporting green, the orchestrator reads the actual command output.
