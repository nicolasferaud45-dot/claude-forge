# Agents

Ten subagents in `.claude/agents/forge-*.md`, each a fixed system prompt with a narrow role, a tool allowlist and a strict output contract.

## Roles and tools

Each agent's tool allowlist enforces its role: reviewers have no Edit or Write, and the analyst, architect and critic have no Bash.

- **scout**: read-only reconnaissance and S/M/L triage; returns markdown only, the orchestrator saves it.
- **analyst**: writes `brief.md` with 3–8 checkable ACs and at most 3 blocking questions. Given a story file, it copies the story's `AC-n` verbatim and may only add `AC-T` technical ones, so the judge grades the product owner's contract.
- **architect**: 2–3 genuinely different options, a decision with its trade-off, numbered steps, AC-to-test map. Revises from critiques and must rebut or fix every blocker and major.
- **critic**: adversarial plan review; verdict `revise` only if a blocker or major exists, at most 10 findings.
- **builder**: implements the plan step by step, never proceeds on red, never edits the tester's files, appends to `build-log.md`.
- **tester**: Mode write and Mode triage, see [[pipeline#Build and test loop]]. Never edits production code. Names tests by ticket key and AC/TC id at the lowest level that proves the AC, see [[po-kit#Automated tests]].
- **reviewer**, **security**, **ux**: read-only, JSON findings only.

## Findings contract

Testers and reviewers return one JSON object with a dimension, a verdict and findings with severity blocker, major, minor or nit. The orchestrator decides loops from this JSON alone.

Verdict is `fail` iff any blocker or major exists; the tester also uses `written` after Mode write. Every reviewer finding must cite `file:line` and a concrete failure or attack scenario — no scenario, no finding. This keeps findings few and actionable, and lets the orchestrator filter them with `jq` instead of reading them.

## Judge

The judge is the final gate and has seen none of the discussion: it grades artifacts and code only. It may run commands but does not edit production code.

It verifies each AC itself, checks for unresolved blocker or major findings, and scores six dimensions out of 5. Its verdict ends with a *Recette plan* — AC to proving test, regression areas from the orchestrator's `logs/risk.md`, a confidence level — in the same format as the PO's [[po-kit#Delivery check]]. `ship` needs every AC met, green checks, no open blocker or major, and no score below 3. It reuses check logs when the git tree id is unchanged (see [[tokens#Snapshots]]).

## Lessons file

The judge appends 1–3 generalizable lessons to `.forge/lessons.md`, and the scout reads them at the start of the next run. This is the pipeline's only memory across runs.

The file is capped at 25 lines: the judge merges duplicates and deletes lessons that no longer hold, because every future scout pays to read it.
