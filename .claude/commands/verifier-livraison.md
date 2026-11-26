---
description: Check a delivered ticket against its acceptance criteria and get a recette plan sized by risk - what to test, which regression to run, how confident to be
argument-hint: <KEY> <branch, commit or merge request>
---

Check the delivery of $ARGUMENTS against its acceptance criteria and plan the recette.

1. Find the story, bug or epic folder of the key (`INDEX.md`), its `story.md` / `bug.md` and its repository
   under `source/` (from `Code read at`, or ask me). `git -C source/<repo> fetch --all --quiet`.
2. Range: the delivered branch or commit I gave, against the branch it merges into (ask me only if
   neither `origin/develop` nor `origin/main` exists). Nothing is checked out: work on refs.
3. Risk, deterministic and free: run `python3 -I <forge dir>/change_risk.py --repo source/<repo> --base <target>
   --head <delivered ref>` into the folder's `risk.md` (forge dir: `.claude/forge/` or `~/.claude/forge/`).
   Read its first two lines only.
4. If I attached the developer's forge `verdict.md`, keep its path for the agent.
5. Call the `neos-delivery-check` agent once with: the story path, the repo, the range, the `risk.md`
   path and the verdict path if any. Save its answer as the folder's `verification.md`.
6. Tell me in ≤ 8 lines: the confidence and why, ACs not met or untested (as **Q1**, **Q2**… when I must
   decide), the must-test list, the regression areas by depth. Propose to record outcomes after recette
   with `/resultat-story`.
