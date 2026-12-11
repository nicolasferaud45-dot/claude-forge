# <KEY> — Code survey

Code read at: `<repo>@<short-sha>` (<date>) · Story: [story.md](story.md)

What the code does **today**, where the need touches it. Facts only: no change, no solution, no AC per row:
the developer and their agent choose the solution. Attached to Jira with the story; built from the PO's
`analysis.md`, which stays in the PO repository.

Paths are **relative to the repository root** (as in `git ls-files`), never prefixed with `source/<repo>/`.

## Areas the need touches

| File:lines | What it does today | Confidence |
|------------|--------------------|------------|
| `path/to/file.ts:120-140` | <behaviour, callers, data it reads or writes, one line> | verified |
| `path/to/other.java:55` | <…> | inferred — <why not verified> |

Confidence: **verified** = read at that commit · **inferred** = reasoned, not read.

## Similar existing features

- <feature, screen or flow that already does something close — `file:line` — delete if none>

## Measured data

- <figure, query, date, environment — e.g. "3 % of rows have a null X" — delete if none>

## Constraints and pitfalls

- <shared code, other callers, legacy rule, data quirk found on the way — delete if none>

## Not explored

- <areas, repos or layers nobody looked at: the scope is open beyond this survey>
