---
description: Monthly review of metrics.csv - do the judge's scores predict real outcomes? Where does Claude go wrong?
---

Review `metrics.csv` (refresh it first: run `story_metrics.py` with `--csv metrics.csv` on every folder
under `stories/`, `bugs/` and `epics/`).

Answer in at most 25 lines, with small tables:

1. **Trend** — the key outcome measures over time: Impact map recall (`impacts_missed`), ACs met at
   first pass, developer questions per story, recette bugs from a missing AC, hypotheses cross-checked.
2. **Calibration** — do the judge's scores predict the outcomes? E.g. stories scored 5 in testability
   but with developer questions or recette bugs. Name the score that predicts badly and suggest how to
   reword its rubric in `.claude/commands/mesure-story.md`.
3. **Where Claude goes wrong** — corrections (PO right vs Claude right; the `[kind]` tag of each
   `Correction [kind]:` line in `notes.md`) and missed impacts (the kinds `/resultat-story` wrote in
   `notes`), grouped by kind: data-model, business-rule, ux, integration, other. Propose at most three lines to add to `CONTEXT.md`
   so future sessions check those first.
4. One next action.

Measures inform decisions; never turn them into a gate.
