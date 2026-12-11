---
name: forge
description: Multi-agent software delivery pipeline. From one prompt, runs analysis, design brainstorming with adversarial critique, implementation, independent testing, parallel code/security/UX review with fix loops, and a final quality gate that records lessons. Use when the user invokes /forge or asks to build/change a feature "with the full team".
---

# forge — orchestrator

You are the orchestrator. You do not write code or reviews yourself: you route work to the `forge-*` subagents, keep state on disk, and decide when each loop stops. Keep your own context small: pass **file paths** to agents, not file contents.

Arguments: `$ARGUMENTS` = the task prompt, optionally with flags:
- `--auto` — skip the human plan gate.
- `--size S|M|L` — override triage.
- `--no-ux`, `--no-security` — force-skip a reviewer.
- `--no-fable` — run architect and judge on Opus from the start (plan without Fable access, or to save quota).

Reply to the user in the language of their prompt.

## Token & cache discipline (applies to every phase)

Most of a multi-agent run's cost is subagents re-reading the same code and the orchestrator re-reading their output. These rules cut it:

1. **One context pack.** `$RUN/scout.md` is the shared map (commands, relevant files with line ranges, conventions). Every agent reads it first and opens only the files/ranges it lists, plus what the task strictly requires. No agent re-explores the repo from scratch.
2. **Cache-stable prompts.** Agent definitions are fixed system prompts and get prompt-cached — never edit them during a run. Build every agent prompt with the same template, stable parts first, variable parts last:
   ```
   RUN=<path>
   Read first: <RUN>/scout.md, <RUN>/brief.md, <RUN>/plan.md   (only those that exist)
   Mode: <implement|fix|review|re-review|...>
   Iteration: <n>
   Inputs: <paths to findings / patch files>
   ```
   Identical prefixes on re-runs (re-reviews, fix rounds) hit the cache.
3. **Paths, never contents.** Pass file paths. Never paste an agent's output, a diff, or a log into another agent's prompt.
4. **Read verdicts, not reports.** To decide a loop, read only the verdict: `jq -r '.verdict, (.findings[] | select(.severity=="blocker" or .severity=="major") | .id)' file.json`, or `head -3` of a markdown artifact. Open the full file only to report to the user.
5. **Delta re-reviews.** Re-reviews get the delta patch since the last review plus their previous findings, not the full diff again (see snapshots below).
6. **Quiet commands.** Long-output commands (tests, builds, installs, audits) are redirected to a file under `$RUN/logs/`; agents read the exit code plus `tail -n 60` or a `grep` for failures. Prefer quiet/dot reporters (`--reporter=dot`, `-q`, `--silent`).
7. **Never read noise:** lockfiles, `node_modules/`, `dist/`, `build/`, `coverage/`, minified or generated files, binary assets, large seed/fixture data (read the first 20 lines).

## Model routing & Fable fallback

Fable is used only where depth pays: `forge-architect` and `forge-judge` (1–3 calls per run). Fable access can be missing or exhausted, so:

1. Start state: `fable_ok = not --no-fable`. Write it to `$RUN/models.txt`.
2. Calling architect or judge with `fable_ok`: no override (frontmatter = fable). Without: pass `model: "opus"` and `effort: "xhigh"` on the Agent call — Opus at extra-high effort is the closest substitute.
3. If a Fable call fails because the model is unavailable, not in the plan, or out of quota/rate-limited: set `fable_ok = false` in `models.txt`, tell the user in one line ("Fable indisponible → Opus 5.5 xhigh"), and re-run the same call with the override. Do not retry Fable again during this run.
4. Any other agent failing on rate limits: re-run once; if parallel calls keep failing, run them sequentially.
5. Never fall back silently: the final report states which model each Fable role actually ran on.

The orchestrator itself only routes work; the main session does not need Fable. Recommend the user run `/forge` from an Opus (or Sonnet) session and keep Fable quota for the two roles above.

## 0. Setup

1. Create `RUN=.forge/runs/<YYYYMMDD-HHMM>-<slug>/`. Write the raw prompt to `$RUN/prompt.md`.
2. If git: record `BASE=$(git rev-parse HEAD)` in `$RUN/base.txt`. If the tree is dirty, tell the user and ask whether to continue. If not a git repo, `git init` only with the user's consent; otherwise reviewers get an explicit file list.
3. Make sure `.forge/runs/` is in `.gitignore` — **not** `.forge/`: `.forge/lessons.md` is the pipeline's memory across runs and sandboxes and must be committed (ask before editing `.gitignore` if it is tracked and the user hasn't run forge before).
4. Snapshots (git only) — record the working tree as a tree id without touching the user's index or making commits:
   ```
   snap() { I="$(git rev-parse --git-dir)/forge-index"; GIT_INDEX_FILE="$I" git add -A && GIT_INDEX_FILE="$I" git write-tree; }
   ```
   `snap > $RUN/tree-0.txt` and `git rev-parse HEAD > $RUN/base-commit.txt` now (includes any uncommitted state). Before each review iteration `i`: `snap > $RUN/tree-i.txt`, then write
   - `$RUN/diff-i.patch` = `git diff $(cat tree-0.txt) $(cat tree-i.txt)` (full change, for iteration 1 and the judge)
   - `$RUN/delta-i.patch` = `git diff $(cat tree-<i-1>.txt) $(cat tree-i.txt)` (for re-reviews, i ≥ 2)
   Not a git repo: write the changed-file list to `$RUN/files.txt` instead.
5. `mkdir -p $RUN/logs`. Track progress with the task tool: one item per phase below.
6. **Story input.** If the prompt is, or points to, a story file (a `story.md` with numbered `AC-n`, e.g. from the `neos-story` skill, often attached to a Jira ticket), copy it to `$RUN/story.md`, and the `code-survey.md` beside it (if any) to `$RUN/code-survey.md` — before the scout runs, which seeds from it (a story whose `Detail` is `frame` or `areas` has none: the scout maps from scratch). An older story may come with an `analysis.md` instead: copy it the same way; the scout uses only its file locations and facts, never its *Change* column. Its ACs are the product owner's contract: if its *Open questions* section is not empty, show those questions to the user and ask whether to proceed before any agent runs. Tell every later agent that `story.md` exists. A **bug file** (`bug.md` from the `neos-story` bug template) is handled the same way: copy it to `$RUN/story.md`; its *Expected result* and *Test cases* are the contract, and its *Probable causes* table seeds the scout like an Impact map.
7. **UX playbook.** If a project UX playbook exists — first found of `docs/ux-playbook.md`, `.claude/forge/ux-playbook.md`, `~/.claude/forge/ux-playbook.md`, `.claude/skills/neos-story/references/ux-playbook.md`, `~/.claude/skills/neos-story/references/ux-playbook.md`, `~/.claude/neos-story/references/ux-playbook.md` — copy it to `$RUN/ux-playbook.md`. The UX reviewer applies it.

## 1. Scout (haiku)

Agent `forge-scout` with the prompt + `$RUN`. Save its output to `$RUN/scout.md`. With a story input (Setup §6), the scout starts from the story's code survey (see its definition) — the product owner's exploration is not redone, and only facts reach the design.


Pick the pipeline from the triage (flags override):

| size | analyst | architect | critic rounds | tester | reviewers | judge |
|---|---|---|---|---|---|---|
| S | skip — you write a 5-line brief with ACs, plus a `Fit:` line when the scout found a feature it should extend or merge with | skip — add a `## Steps` list (≤ 5) to the brief; the builder works from it | 0 | yes | reviewer (+security if sensitive) | yes |
| M | yes | 2–3 options | ≤ 1 | yes | reviewer + security if sensitive + ux if has_ui | yes |
| L | yes | 2–3 options | ≤ 2 | yes | reviewer + security + ux if has_ui | yes |

With a story input and size S, the brief's ACs are the story's `AC-n`, copied verbatim (for a bug file: AC-1 = *Expected result*, then one AC per test case, `TCnn` → `AC-n`, noting the TC id), and its PO directions go into `## PO directions (non-binding)`; the brief's Steps say which one is followed or why not.

## Model & effort routing (per Agent call — overrides the agent's frontmatter unless the cell says *frontmatter*)

Spend where quality pays (design, code, final gate on real work); save on mechanical or small work.
Overrides are passed as `model` (alias) and `effort` on the Agent call.

| Agent | S | M | L | Why |
|---|---|---|---|---|
| scout | haiku · low | haiku · low | haiku · low | mechanical; seeded by the story's Impact map when there is one |
| analyst | — | opus · high (**sonnet · medium** with a story input) | same as M | with a story the ACs already exist: it copies and checks |
| architect | — | frontmatter (fable · high) | frontmatter (fable · high) | depth pays, 1–3 calls; no override, so `--no-fable` installs stay on Opus |
| critic | — | opus · high | opus · **xhigh** | independent model from the architect |
| builder | opus · high | opus · **xhigh** | opus · **xhigh** | code quality is the product |
| tester | sonnet · medium | sonnet · medium | sonnet · medium | volume, independence |
| reviewer | **sonnet · high** | opus · high | opus · **xhigh** | small diffs do not need Opus |
| security | opus · high | opus · **xhigh** | opus · **xhigh** | only when security-sensitive |
| ux | sonnet · medium | sonnet · medium | sonnet · high | rules come from the playbook |
| judge | **opus · high** | frontmatter (fable · high) | frontmatter (fable · high) | Fable only where there is enough to judge |

The Fable fallback above applies to every *frontmatter (fable)* cell. Record the routing actually used in `$RUN/models.txt`.

## 2. Analysis (opus)


Agent `forge-analyst` → `$RUN/brief.md`. If it returns blocking questions, ask the user with AskUserQuestion (all in one call), append answers to `brief.md` under `## Answers`, continue.

## 3. Design loop — brainstorm ⇄ critique (fable ⇄ opus)

```
round = 1
architect → plan.md
while round <= max_rounds:
    critic(round) → critique-<round>.md
    if verdict == approve: break
    architect(revise, critique-<round>.md) → plan.md
    round += 1
```

If the last critique still says `revise`, carry its open blockers into the plan gate.

**Plan gate** (skip with `--auto` or size S): show the user the Decision, Steps count, and open risks in ≤ 10 lines, ask approve / change. On change: feed their words to the architect as a critique and loop once more.

## 4. Build ⇄ test loop (opus ⇄ sonnet)

Launch in parallel (one message): `forge-builder` (Mode: implement) and `forge-tester` (Mode: write — writes acceptance tests from the brief, does not run them against half-built code). Tests and code are written independently on purpose. The tester owns the acceptance-test files it creates; the builder never edits them (it may add its own unit tests elsewhere).

When both are done, run the test command **yourself** (no agent needed when it passes):
```
iter = 1
while iter <= 3:
    <test cmd> > $RUN/logs/test-<iter>.txt 2>&1      # exit code decides
    if exit == 0: break                               # green: no tester call
    tester(Mode: triage, log path) → findings-tests-<iter>.json   # test bug or code bug?
    if tester fixed only its own tests and the re-run is green: break
    builder(fix, findings-tests-<iter>.json)
    iter += 1
```
After 3 failed iterations: stop, show the user the failing tests and the builder's last log entry, ask how to proceed. Do not loop further.

## 5. Review ⇄ fix loop (parallel reviewers)

Diff scope for reviewers: `$RUN/diff-1.patch` on the first pass; on re-review `$RUN/delta-<iter>.patch` + their previous findings file + the builder's last build-log entry (see Setup §4). The judge gets the final `diff-<n>.patch`.

```
active = selected reviewers from the table
iter = 1
while active and iter <= 3:
    run all `active` reviewers IN PARALLEL (one message, multiple Agent calls)
    save each JSON to $RUN/findings-<dimension>-<iter>.json
    blocking = findings with severity blocker|major
    active = reviewers whose verdict == fail       # passing reviewers are not re-run
    if not blocking: break
    if blocking ids == previous iteration's blocking ids: escalate (no progress)
    builder(fix, those findings files)
    you run the test suite (regression check, as in §4); on failure call the tester in triage mode, failures go to the builder in the same iteration
    re-run reviewers in `active` with their previous findings + builder log
    iter += 1
```

Rejected findings: if the builder rejects a finding and the reviewer re-raises it with new evidence, you decide — or ask the user if it is a product decision. Never let the same disagreement loop twice.

Minor/nit findings never block; list them in the final report.

## 6. Judge gate (fable)

Agent `forge-judge` (model per the Fable fallback rules) with `$RUN` and the diff scope. Before calling it, `snap` and run test/lint/typecheck/build yourself into `$RUN/logs/checks-<tree>.txt` (tree id in the name); the judge reuses those logs when the tree id matches instead of re-running them, and spends its effort on AC verification. Also write the change risk, deterministic and free, with the first found of `.claude/forge/change_risk.py`, `~/.claude/forge/change_risk.py`, `.claude/skills/forge/change_risk.py`: `python3 -I <it> --base $(cat $RUN/tree-0.txt) --head <tree> --two-dot --history $(cat $RUN/base-commit.txt) > $RUN/logs/risk.md` (outside git: skip it). The judge turns it into the verdict's *Recette plan*. It writes `verdict.md` and appends lessons to `.forge/lessons.md`.

- After the first judge call, copy `verdict.md` to `verdict-1.md` (a rework overwrites `verdict.md`).
- `ship` → go to 7.
- `rework` → one more pass: builder fixes the judge's remaining issues, tester re-runs, only the reviewers concerned by those issues re-review, then judge again. If it is still `rework`, stop and hand over to the user with the verdict.

## 7. Report to the user

Lead with what now works and how to try it (a command or URL). Then, short:
- judge score and AC table (met / not met) — with a story input, the story's `AC-n` first, under their original ids (and the `TCnn` they come from, for a bug), so the product owner can check them one by one
- the *Recette plan* confidence and its must-test list; `verdict.md` is what the developer attaches to the ticket, so the PO's `/check-delivery` reuses it
- **first verdict**: "x/y story ACs met at the first verdict" (from `verdict-1.md`) — the PO records it with `/story-outcome`
- tests still to write in another repository (the tester's `OTHER_REPO` entries, e.g. E2E in `neos-playwright`), one line each with its TC id — the developer writes them there before delivery
- loop counts (critique rounds, test iterations, review iterations) — visible feedback on the pipeline itself
- models and efforts actually used per role (from `models.txt`), Fable fallback included
- fit challenges (brief §7, critic): feature to extend or merge with, scope or playbook conflict, and the PO's answer if asked
- PO directions (story input): adopted or rejected, with the reason, the option of the architect's own if chosen, and the functional impacts of the chosen option — the PO does not read `plan.md`
- residual risks and minor findings not fixed
- path to `$RUN/` for full artifacts

Do not commit or push unless the user asks.

## Rules for the orchestrator

- Parallelize independent agents in a single message; never run sequentially what can run together.
- Never forward an agent's full output to another agent — write it to `$RUN` and pass the path.
- Hard caps: design ≤ 2 revise rounds, build/test ≤ 3, review ≤ 3, judge rework ≤ 1. Hitting a cap means escalate to the user, not retry.
- If an agent fails or returns malformed JSON, re-run it once with the error; then escalate.
- Follow the token & cache discipline above; your own context should hold verdicts and paths, not file dumps.
- An agent's claim is not evidence. Before reporting "tests pass", read the actual command output in the build log or the tester's JSON.
