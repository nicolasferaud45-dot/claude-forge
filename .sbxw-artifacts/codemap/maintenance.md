# Maintenance

Changes to forge are checked without the PO asking: a repository `CLAUDE.md` sets the review rules and a script enforces what can be checked mechanically.

## Rules

The root `CLAUDE.md` makes every session that edits forge run an efficiency review, a consistency review and a role-boundary check before calling a change done, then update this map and open a PR.

The PO asked for optimisations and coherence to be applied on every change without having to request them. The rules name the levers that matter here: model and effort per task, code exploration in read-only agents, paths not contents, and size budgets for files read on every use. The file sits at the repository root, so `install.sh`, which copies only agents, skills and commands, never ships it to projects.

## Check script

[[scripts/check.sh]] verifies agent frontmatter, read-only tool allowlists, skill references, README coverage of commands, size budgets, known invariants, all four installer modes and the code map.

A PreToolUse hook in the repository's `.claude/settings.json` runs it through [[scripts/hooks/check-before-commit.sh]] on any `git commit` and blocks the commit with exit 2 when a check fails. Faults injected by hand (missing effort, an editing reviewer, a broken reference) were caught. A new invariant should get a check here rather than a line in a document.
