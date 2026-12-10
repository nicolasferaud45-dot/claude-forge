# Maintenance

Changes to forge are checked without the PO asking: a repository `CLAUDE.md` sets the review rules and a script enforces what can be checked mechanically.

## Rules

The root `CLAUDE.md` makes every session that edits forge run an efficiency review, a consistency review and a role-boundary check before calling a change done, then update this map and open a PR.

The PO asked for optimisations and coherence to be applied on every change without having to request them. The rules name the levers that matter here: model and effort per task, code exploration in read-only agents, paths not contents, and size budgets for files read on every use. The file sits at the repository root, so `install.sh`, which copies only agents, skills and commands, never ships it to projects.

## Check script

[[scripts/check.sh]] verifies agent frontmatter, read-only tool allowlists, skill references, README coverage of commands, size budgets, known invariants, all four installer modes and the code map.

A PreToolUse hook in the repository's `.claude/settings.json` runs it through [[scripts/hooks/check-before-commit.sh]] on any `git commit` and blocks the commit with exit 2 when a check fails. Faults injected by hand (missing effort, an editing reviewer, a broken reference) were caught. A new invariant should get a check here rather than a line in a document.

## Behaviour evals

`scripts/eval-po.sh` runs real `claude -p` sessions of the epic flow on a fixture and grades the files they write; `check.sh` only checks structure.

Anthropic's skill-creator recommends testing a skill by its behaviour, with prompts, objective assertions and a run without the skill to compare. `check.sh` proves a rule is written, not that Claude follows it. `evals/po/evals.json` holds three cases: framing an epic must raise a planted decision conflict, a PM's code-level solution must stay out of the ACs, and the proposal check must find planted no-go breaches and the ratio to the appetite. [[evals/po/grade.py]] checks files, measures and `metrics.csv`, and writes `grading.json` with `text`, `passed` and `evidence` per assertion, the skill-creator's format. `--baseline` runs the same prompts without the kit. Each case costs an Opus session, so it runs after a change to the epic skills, not on every commit.
