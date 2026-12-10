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
   reword its rubric in `.claude/commands/measure-story.md`.
3. **Where Claude goes wrong** — corrections (PO right vs Claude right; the `[kind]` tag of each
   `Correction [kind]:` line in `notes.md`) and missed impacts (the kinds `/story-outcome` wrote in
   `notes`), grouped by kind: data-model, business-rule, ux, integration, other. Propose at most three lines to add to `CONTEXT.md`
   so future sessions check those first.
4. **Detail level** — by story `detail_level` (frame, areas, detailed): developer questions, `ac_first_pass`,
   `recette_bugs_missing_ac`, `impacts_missed`. Does delegating more cost the PO later? Say which level fits
   which kind of story, from the data, once there are at least 3 stories per level.
5. **Epics** — do the frame scores predict the developer's proposal? Compare `score_coverage` with
   `impacts_missed` (frame misses), `score_testability` with `proposal_acs_covered`, and the appetite with
   `proposal_appetite_ratio` and `proposal_rounds`. Name the frame part that most often causes a Rework or Hold.
6. One next action.

Measures inform decisions; never turn them into a gate.
