# <KEY> — Impact analysis

Code read at: `<repo>@<short-sha>` (<date>) · Epic: [epic.md](epic.md)

Paths are relative to the repository root. **Facts only** — no option, recommendation or design:
choices belong in the epic's *Questions for the developer*.

## Impact map

| File:lines | What is there (fact) | Family | AC | Confidence |
|------------|----------------------|--------|----|------------|
| `path/to/file.java:120-140` | <one factual line> | <family> | AC-n | verified |
| <area or search> | <not reached: why> | <family> | AC-n | NOT checked |

## Families

| Family | Applies? | Why (fact, `file:line` or source) |
|--------|----------|-----------------------------------|
| Exchange formats | yes / no / NOT checked | |

## External facts

- <support end dates, deprecations — each with its source>

## Inventories

<Full lists: modules and their versions, consumers, integrations, test suites and what they cover.>
