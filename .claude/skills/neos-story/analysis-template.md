# <KEY> — Analysis

Code read at: `<repo>@<short-sha>` (<date>) · Story: [story.md](story.md)

Paths are **relative to the repository root** (as in `git ls-files`), never prefixed with `source/<repo>/`:
the developer's agent diffs them against its own clone.

## Impact map

The developer's agent starts from this table instead of exploring the repository from zero.
One row per place the change touches. Keep it current: it is a hand-off, not a diary.

| File:lines | Change | AC | Confidence |
|------------|--------|----|------------|
| `path/to/file.ts:120-140` | <what changes there, one line> | AC-n | verified |
| `path/to/other.java:55` | <…> | AC-n | inferred — <why not verified> |
| <area or search> | <what was not looked at> | AC-n | NOT checked |

Confidence: **verified** = read at that commit · **inferred** = reasoned, not read ·
**NOT checked** = known gap, the developer's agent must explore it.

## Evidence

<Only what a reviewer needs to trust the story: the code paths behind the main risk, measurements,
how they were obtained. Tag claims `[SOURCE] file:line`, `[MEASURED]`, `[INFERRED]`.>

## Hypotheses

| # | Hypothesis | Query (run by the PO) | Result | Verdict | Cross-checked |
|---|------------|-----------------------|--------|---------|---------------|
| H-1 | <what we believe> | `SELECT …` | <pasted result, date, env> | confirmed / refuted | yes — <second query written differently, same figure> / no |

## Directions considered (PO, non-binding — the developer decides)

| Direction (data model / architecture level) | What it solves | Evidence / trade-offs |
|---------------------------------------------|----------------|-----------------------|
| | | |

## Inventories

<Full lists that would bloat the story: consumers, call sites, affected screens, data checks.>
