---
description: Check a delivered ticket against its acceptance criteria and get a recette plan sized by risk - what to test, which regression to run, how confident to be
argument-hint: <KEY> <branch, commit or merge request> [E2E branch in neos-playwright]
---

Check the delivery of $ARGUMENTS against its acceptance criteria and plan the recette.

1. Find the story, bug or epic folder of the key (`INDEX.md`), its `story.md` / `bug.md` and its repository
   under `source/` (from `Code read at`, or ask me). `git -C source/<repo> fetch --all --quiet`.
2. Range: the delivered branch or commit I gave, against the branch it merges into (ask me only if
   neither `origin/develop` nor `origin/main` exists). Nothing is checked out: work on refs.
3. Risk, deterministic and free: run `python3 -I <forge dir>/change_risk.py --repo source/<repo> --base <target>
   --head <delivered ref>` into the folder's `risk.md` (forge dir: `.claude/forge/` or `~/.claude/forge/`).
   Read its first two lines only.
4. E2E tests live in their own repository (`source/neos-playwright`, or the one I name): when the ticket has an
   E2E test case, fetch it and use the E2E branch I gave, else the branch named after the key, else ask me.
   If I attached the developer's forge `verdict.md`, keep its path. If I pasted a test run (Maven, `ng test`,
   Playwright summary), save it as the folder's `test-run.txt`. There is no CI report yet: without a pasted
   run, the tests were not run, and the agent says so.
5. Call the `neos-delivery-check` agent once with: the story path, the repo, the range, the `risk.md`
   path, and the E2E repository and range, verdict path and `test-run.txt` path if any. Save its answer as the folder's `verification.md`.
6. Tell me in ≤ 8 lines: the confidence and why, ACs not met or untested (as **Q1**, **Q2**… when I must
   decide), test cases without an automated test or written at another level than suggested, the must-test
   list, the regression areas by depth. Propose to record outcomes after recette
   with `/story-outcome`.
