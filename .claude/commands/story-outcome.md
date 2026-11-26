---
description: Record real outcomes of a story (forge report, recette, impacts the developer found) in metrics.csv
argument-hint: <KEY> [paste the forge report or recette notes]
---

Record the real outcomes of $ARGUMENTS — the measures that say whether the story was actually good.

1. From what I paste (forge final report, recette notes, developer feedback), or by asking me in one go
   for what is missing, determine:
   - `ac_first_pass` — share of the story's ACs met at the forge judge's first verdict (e.g. `7/8`);
   - `impacts_missed` — impacts the developer found that were not in the Impact map (count, and list them,
     each with a kind: data-model, business-rule, ux, integration, other);
   - `recette_bugs_missing_ac` — recette bugs caused by a missing or wrong AC (count, and list them).
2. Save: `python3 -I <neos-story skill dir>/scripts/story_metrics.py <folder> --root . --csv metrics.csv
   --set ac_first_pass=<x/y> --set impacts_missed=<n> --set recette_bugs_missing_ac=<n> --set notes="<kinds and short summary>"`.
3. If the work is delivered, offer to set the status to `Done` (then commit).
4. If `verification.md` exists, note in `notes.md` the risk level of the area each recette bug came from:
   bugs in areas rated low mean the change-risk thresholds need adjusting (`/metrics-review` reads it).
5. Each missed impact or missing AC is a lesson: propose one line for the story's `notes.md` and, if it
   is a pattern (the same kind of impact missed twice), one line for `CONTEXT.md` so the next stories
   look for it.
