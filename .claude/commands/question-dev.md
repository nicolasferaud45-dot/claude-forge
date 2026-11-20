---
description: Log a developer's question on an epic or story and draft the PO's answer
argument-hint: <KEY> <the developer's question, pasted>
---

A developer asks, about $ARGUMENTS

1. Find the epic or story folder for the key. Follow the "Answer the developer" procedure of the
   `neos-epic` skill (for a story, skip that skill's epic-specific Finish).
2. Log the question verbatim in its `questions.md` (create it from the template if missing), status `open`.
3. Classify it (PO decision / fact / developer decision), read what the answer needs (epic, analysis,
   decisions, read-only code), and draft the answer.
4. Show me the draft and wait. After my approval: mark it `answered`, update the epic or story if the
   answer changes it, and give me the reply text ready to paste into Jira. Refresh the folder's
   measures (`story_metrics.py <folder> --csv metrics.csv`): `dev_questions` counts `questions.md` entries.
