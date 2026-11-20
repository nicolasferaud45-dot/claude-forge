---
description: Write a NEOS bug ticket - scenario, actual vs expected, impact, since when, probable causes, non-binding directions
argument-hint: <short description or Jira key>
---

Write a bug ticket for: $ARGUMENTS

1. Load the `neos-story` skill (section "Bugs") and its `bug-template.md`.
2. Ask me, in one go, only for what I have not given: steps, environment and test data, actual vs
   expected, who is affected and how often, workaround, last version where it worked.
3. Create `bugs/<KEY>-<slug>/bug.md` (Jira key, or the next free `BUG-NNN`) and `notes.md`.
4. Look for probable causes with `neos-code-scout`. If I gave a working and a failing version, ask it
   for the commits between the two tags that touch the area (`git log <good>..<bad> -- <paths>`).
   Each cause gets evidence and a confidence.
5. End with what is missing for Ready, and one next action.
