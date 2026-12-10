---
description: Measure a story or epic - automatic measures plus an independent judge's scores, saved to metrics.csv
argument-hint: <KEY>
context: fork
agent: general-purpose
model: opus
effort: high
---

Measure $ARGUMENTS. You are an **independent judge**: you did not write this story and you have not seen
the conversation that produced it. Read only — change nothing except `metrics.csv`.

1. Find `stories/$ARGUMENTS-*/`, `bugs/$ARGUMENTS-*/` or `epics/$ARGUMENTS-*/`. Run the automatic measures:
   `python3 -I <neos-story skill dir>/scripts/story_metrics.py <folder> --root . --csv metrics.csv`
   (the skill dir is the first that exists of `.claude/skills/neos-story`, `.claude/neos-story`,
   `~/.claude/skills/neos-story`, `~/.claude/neos-story`).
2. Read the folder's `story.md` / `bug.md` / `epic.md`, `CONTEXT.md`, the `decisions/` whose title touches the
   ticket, and Part 1 of the tickets it depends on (up to `## For developers`); `analysis.md` only to check a claim. For a
   `ui-change` story, also the `neos-story` skill's `references/ux-playbook.md`, by section (§1–§7).
3. Score 1–5, each with a one-line reason quoting the story:
   - **testability** — could a tester write a test for every AC as written?
   - **comprehension** — would a developer reading only Part 1 know what to build and how it is checked?
   - **coverage** — are the relevant AC-checklist cases there (nominal, empty, error, cancel/restore,
     multi-tab, auto-refresh, persistence)? Irrelevant cases do not count against it.
   - **consistency** — any contradiction with CONTEXT.md, decisions or related stories? (5 = none)
   - **ux** — playbook compliance (pattern, icons, statuses, alerts, accessibility); `n/a` if no UI.
   For an **epic**, score the PM's frame instead (`ux` is `n/a`):
   - **testability** — is every outcome AC checkable without reading code, and does the *Test focus* say
     what must be proven before Done (ACs, non-regression of *Must not change*, where) without test cases?
   - **comprehension** — could a feature lead start from `epic.md` alone: problem, direction and its
     signal, priority, appetite, constraints?
   - **coverage** — would the impact radar avoid a scope surprise: decisions, tickets in flight,
     `CONTEXT.md` scope, journeys and personas, contracts, areas touched? Name one impact it lacks, if any.
   - **consistency** — as above; and do the no-gos fit the appetite?
   - **altitude** — does it leave the analysis to the developer (no `file:line`, classes, step-by-step
     solution, story breakdown or estimate outside the non-binding directions)? 5 = none.
   Judge a story against its `Detail` level: a `frame` story is not marked down for having no code references.
   Be strict and concrete; a 5 needs no reservation at all.
4. Save the scores: rerun the script with `--csv metrics.csv --set score_testability=<n> --set
   score_comprehension=<n> --set score_coverage=<n> --set score_consistency=<n> --set score_ux=<n|n/a>`
   (an epic adds `--set score_altitude=<n>`).
5. Return at most 15 lines: the automatic measures needing attention, the five scores with their reasons,
   and the three most valuable improvements. Measures inform; they never block.
