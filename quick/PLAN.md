# Port of the PO kit to AWS Quick desktop — plan (steps 1–3 done, step 4 = real test)

Decided with the PO (2026-12-10): port the **PO kit only** (not the /forge pipeline); NEOS code stays
readable in Quick through a local folder set to **Read Only**.

## Facts checked (Dec 2026)

- Quick desktop loads Agent Skills (`SKILL.md`), imported via Customize → Skills → Create → From folder
  (snapshot: re-import after each change). Skills and plugins run only in the desktop app.
- Skill frontmatter seen in AWS samples: `name`, `display_name`, `icon`, `description` (≤ 1024 chars),
  `trigger`, `patterns` (regex + confidence), `tools`. Name ≤ 64 chars; instructions < ~5000 tokens.
- Plugin folder: `plugin.json` (schema agent-plugins.org 1.0.0), `mcps.json` `[]`, `tasks.json` `[]`,
  `skills/<name>/`. Reference sample: github.com/aws-samples/sample-aidlc-discovery (one entry skill,
  `modules/*.md` loaded with `file_read` only when needed).
- aidlc-discovery v3.2 (checked 2026-12-10): entry `tools: [file_read, file_write, run_python, open_in_session_tab]`;
  an entry skill of 24 KB works; `run_python` may not read the skill's own folder (their journey script has
  `SHELL = None` for that case) → our scripts are copied to `.neos-po/` in the working folder.
- Tools seen in samples: `file_read`, `file_write`, `folder_list`, `load_skill`, `file_copy`,
  `run_python_on_device`, `run_python_on_device_with_write`, `open_in_session_tab`.
- Local folders: Customize → Knowledge, access Full / Read Only / Ask each time.
- Custom agents: name, description, instructions (≤ 50,000 chars), knowledge (spaces), export to JSON
  (schema not published). Response mode per agent: Fast / Balanced / Smart (+ thinking effort). PO decision: **Smart everywhere**, never Fast/Balanced.
- **No model choice**: only a mode; the mapping to a model is server-side and undocumented.
- No hooks, no slash commands, no subagents with their own model; git not verified (Python on device may reach it).

## Mapping Claude Code → Quick

| Claude Code | Quick |
|---|---|
| skills `neos-story`, `neos-epic` | modules of one skill `neos-po` |
| 13 commands `/…` | modules; the user types the localized name without `/` (`nouvelle-story NEOSAM-1`); skill `patterns` match them |
| agents critic, proposal-check, delivery-check, judge (`/measure-story`) | 4 Quick custom agents, mode Smart, opened in a **new chat** (keeps independence) |
| `neos-code-scout`, `neos-doc-scout` | read in the main chat (no separate context in Quick) |
| hooks (metrics, INDEX, guide, session guard) | the skill runs `story_metrics.py` after each save and `--index` at chat start; guard dropped ("one chat = one story") |
| git (branch, commit, merge) | try via Python; else give the commands to run in a terminal |
| `change_risk.py` (needs git) | same: run on device, else the user runs it and pastes |
| model/effort routing | response mode **Smart everywhere** (main chat and the 4 reviewer agents) — PO decision 2026-12-10 |

## Build

`scripts/build-quick.py [--lang fr|en|es]` → `dist/quick/neos-po/` (+ zip). Shared content is copied from
`.claude/` (templates, references, examples, scripts, command bodies, agent bodies) so the Claude Code kit
stays the single source; only `quick/SKILL.md` (entry + workspace rules + mapping) and `quick/README.md`
(install guide, fr) are hand-written. `scripts/check.sh` gets a check: build runs, frontmatter limits,
every module referenced exists, no `/command` leak, agent instructions ≤ 50,000 chars.

## Next steps

1. ~~Write `quick/SKILL.md` and `quick/README.md`.~~ Done.
2. ~~Write `scripts/build-quick.py`; build; check sizes.~~ Done: SKILL.md 10.6 KB built, description 643 chars, agents ≤ 7.4 KB.
3. ~~Add the check to `scripts/check.sh`; README section; codemap section `quick`.~~ Done (check 10b, codemap `quick.md`).
4. Test for real in Quick desktop (PO): import, `aide`, `nouvelle-story`, a critic review. Also check: `run_python` reaches the working folder and git; custom agents read local
   folders (else `review-bundle.md`); `patterns` trigger on `aide` / `nouvelle-story`.
   Script: `quick/test/TEST-CASE.md` (fr), workspace from `quick/test/prepare-test.sh`; Quick writes
   `quick-test-report.md`, which feeds the next fixes.
