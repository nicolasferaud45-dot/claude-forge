# <KEY> — Impact analysis

Code read at: `<repo>@<short-sha>` (<date>) · Epic: [epic.md](epic.md)

**PO record — never attached to Jira.** The developer gets a `code-survey.md` with the facts only
(`../neos-story/code-survey-template.md`).

Paths are relative to the repository root. **Facts and tested hypotheses only** — the PO's directions
live in `epic.md` (non-binding), choices in its *Questions for the developer*.

## Impact map

| File:lines | What is there (fact) | Family | AC | Confidence |
|------------|----------------------|--------|----|------------|
| `path/to/file.java:120-140` | <one factual line> | <family> | AC-n | verified |
| <area or search> | <not reached: why> | <family> | AC-n | NOT checked |

## Families

| Family | Applies? | Why (fact, `file:line` or source) |
|--------|----------|-----------------------------------|
| Exchange formats | yes / no / NOT checked | |

## Hypotheses

| # | Hypothesis | Query (run by the PO) | Result | Verdict | Cross-checked |
|---|------------|-----------------------|--------|---------|---------------|
| H-1 | | `SELECT …` | | | yes — <second query> / no |

## External facts

- <support end dates, deprecations — each with its source>

## Inventories

<Full lists: modules and their versions, consumers, integrations, test suites and what they cover.>
