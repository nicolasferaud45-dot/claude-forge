# NEOS — Story & Mockup Playbook

How to produce, for any NEOS ticket, a **clean story** and a **high-fidelity HTML mockup** matching
NEOS Web. Derived from NEOSAM-5216 (*Filter transmission from alert*).

Two ways to use this file:

- **As a reference** — read the sections below while working.
- **As a prompt** — copy §7 into a new session, fill the two placeholders, attach the ticket export.

---

## 1. Non-negotiable principles

| # | Principle | Why |
|---|-----------|-----|
| 1 | **Tokens come from the source, never from the eye** | A mockup built by guessing colours reads as "close-ish" and gets rejected in review. Every colour, height and border below was read from a `.scss` file. |
| 2 | **The mockup runs, it is not a picture** | Clicking the new control must produce the specified state. A static image cannot demonstrate AC-3 ("existing filter is replaced"). |
| 3 | **Verify in a browser, screenshot the proof** | "It should render fine" is not a deliverable. Drive it with Playwright and assert the values. |
| 4 | **The story answers every review comment** | Reviewer questions from the ticket become a resolved-questions table. Nothing stays open. |
| 5 | **ACs are one line, testable, numbered** | `AC-6` is quotable in a review, a test name and a bug report. Given/When/Then only when the starting state changes the outcome. |
| 6 | **Technical notes carry `file:line` evidence** | The cost of a story is usually hidden in a shared component. Point at it. |
| 7 | **Mockup ≠ implementation** | The mockup is plain HTML/CSS/JS in `/workspace/tmp/doc/`. Never a real Angular change. |

---

## 2. Where NEOS Web actually lives

| Fact | Value |
|------|-------|
| GitLab project | `apps/neos/tmp-web` (41 MB, full Angular 11 source) |
| Not this one | `apps/neos/neos-client-web` — CI/CD pipeline only; its README states the source is still on Bitbucket |
| Catalog warning | `~/.claude/references/repo-catalog.md` lists `apps/neos/web`, which **does not exist** |
| Clone | HTTPS with `$GITLAB_TOKEN`; SSH keys are not provisioned in the session container |

```bash
# find the right project instead of trusting the catalog
curl -sk -H "PRIVATE-TOKEN: $GITLAB_TOKEN" \
  "$GITLAB_URL/api/v4/groups/apps%2Fneos/projects?per_page=100&simple=true" \
  | tr ',' '\n' | grep path_with_namespace

git clone --depth 50 \
  "https://oauth2:${GITLAB_TOKEN}@gitlab.eurovisionservices.com:7443/apps/neos/tmp-web.git" \
  /workspace/source/tmp-web
```

### Source map

| What | Path (under `src/`) |
|------|---------------------|
| Colour palette | `styles/_colors.scss` |
| Table / status colours | `styles/_table.scss` |
| Global font, `[hidden]` | `styles.scss` |
| Material theme | `material-theme.scss` |
| Toolbar (top bar) | `app/shared/components/toolbar/` |
| Entity tab strip | `app/shared/components/tabbed-container/` |
| Alert panel (warning badge) | `app/shared/components/warning-alert-badge/` |
| Overlay behind the alert panel | `app/core/directives/tool-tip-renderer.directive.ts` |
| Active tab state | `app/core/services/tabs/tabs.service.ts` |
| EVC View screen | `app/pages/create-edit-evc-view/` |
| Grid component + column types | `../projects/table-generator/src/lib/` |
| Labels | `assets/i18n/en.json` |

---

## 3. NEOS Web design tokens (verified)

Paste as CSS variables at the top of every mockup.

```css
:root{
  /* src/styles/_colors.scss */
  --toolbar-bg:#f5f5f5;          /* $material-grey-background-color */
  --panel-bg:#f9f9f9;            /* mat-expansion-panel background */
  --light:#fafafa;               /* $font-color-light */
  --font-secondary-dark:#1f1f1f;
  --shadow-color:#bab3b0;        /* $light-shadow-color — disabled icons, borders */
  --error:#ff0000;
  --amber:#f6b412;               /* WHST clock */
  --navy-blue:#3b0bff;           /* GNVE clock */
  --slimy-green:#3c9616;         /* SGPR clock */
  --blue-dark:#0d47a1;           /* active pill tab */
  /* table-generator.component.scss */
  --th-bg:#e7e7e7;
  --cell-border:#d1d1d1;
}
```

### Chrome

| Element | Spec | Source |
|---------|------|--------|
| Toolbar | height `40px`, bg `#f5f5f5`, padding `0 1rem`, shadow `0 2px 4px rgba(0,0,0,.1)` | `toolbar.component.scss`, `pages.component.scss` |
| Toolbar env tint | qual `#a17cb0` · docker `#0099ff` · local `#00D0ED` | `toolbar.component.scss` |
| Clocks | `02:33 WHST` amber · `08:33 GNVE` navy · `14:33 SGPR` green, weight 500 | `toolbar.component.scss` |
| Tab strip | fixed under the toolbar (`top:40px`), shadow `0 4px 6px rgba(0,0,0,.1)`; background = entity colour; **active tab** bg `#fafafa`, text black | `tabbed-container.component.scss` |
| Unsaved tab | red `●` before the label, with a `#bab3b0` text-shadow halo | `tabbed-container.component.scss` |
| Font | `Roboto, 'Helvetica Neue', sans-serif`; base 13 px | `styles.scss` |
| Hiding | `[hidden]{display:none !important}` — **required**, otherwise `hidden` fails on flex/grid elements | `styles.scss` |

### Entity colours (tab strip background)

| Entity | Primary | Entity | Primary |
|--------|---------|--------|---------|
| EVC View | `#05525c` | Transmission | `#1b4098` |
| Event | `#7ec9e9` | Parent event | `#d78f00` |
| Customer order | `#e21560` | Organization | `#0170a5` |
| Resource | `#01a475` | Contract | `#1ab11d` |
| Incident | `#ff0000` | Schedule | `#e14314` |
| Invoice | `#006666` | Tools | `#7b7b7d` |

Full list: `styles/_colors.scss`, section *Entities colors*.

### Grid (`talan-table-generator` / `neos-table-generator`)

| Element | Spec |
|---------|------|
| Header cell | bg `#e7e7e7`, text `#000`, bold, `border-right:1px solid #d1d1d1` |
| Body row | height `30px`, `padding-left:4px`, border-right `#d1d1d1` |
| Last column | sticky right, `min-width:52px`, centred |
| Filter field label | i18n `tableGenerator.filter` = **"Filter results"** |
| Filter active | class `red-border` on the `mat-form-field` + a `close` clear button |
| Counter | `x / y result(s)` when filtered, `y result(s)` otherwise |
| Empty states | `tableGenerator.noData` = "No content in table" · `noFilteredData` = "No filtered data" |
| Status pill | inline-flex, `height:25px`, `border-radius:25px`, `font-size:11px`, MD elevation shadow |
| New row animation | `newEntryAnim` 1s, yellow `#fff9c4 → #b2b200` |

### Alert panel (`.evc-alert-tooltip`)

```css
padding:10px; background:#fff; border:1px solid #bab3b0;
box-shadow:4px 5px 11px 0 rgba(91,91,91,.97);
border-radius:8px; color:#000; font-size:15px; font-weight:600;
/* .table-content: width:28vw; min-height:20vh; max-height:50vh; overflow-y:scroll */
```

Rows whose alert time is in the past get `.text-red` (`#ff0000`). Source:
`warning-alert-badge.component.scss`.

### Form fields

Outlined box, `height:34px`, `border:1px solid #b3b3b3`, `radius:4px`, floating label 10 px on the
panel background. A **required and empty** field renders solid red (`#ff0000`) with white text —
see the `Category` field in the EVC View criteria panel.

---

## 4. Building the mockup

### Rules

1. **One self-contained `.html` file** in `/workspace/tmp/doc/<TICKET>-mockup.html`. No build, no CDN,
   no external CSS — it must open from a USB stick.
2. **Inline SVG for icons.** Never the Material Icons webfont: the session container has no reliable
   font access, and a failed ligature renders as the raw word `filter_list`. Paths for the common
   ones are in §4.1.
3. **Mock data from the ticket screenshots.** Reuse the real Tx numbers, sources and messages —
   reviewers recognise their own data and trust the mockup faster.
4. **A harness bar at the very top**, visually outside the app (dashed purple border), holding one
   radio per scenario plus an *annotations* toggle. It is the demo control, never NEOS chrome.
5. **Purple callouts** for what the ticket changes (`NEW — …`), hidden by the annotations toggle so
   you can screenshot a clean version.
6. **Every AC that has a visible state gets a scenario.** For NEOSAM-5216: nominal / no active tab /
   unknown Tx No.
7. **Real interactivity for the story's own flow.** Click → state change → clear → restored.
8. Keep the CSS commented with the source file each token came from.

### 4.1 Icon paths (Material Icons, 24×24 viewBox)

| Icon | `d` |
|------|-----|
| `filter_list` | `M10 18h4v-2h-4v2zM3 6v2h18V6H3zm3 7h12v-2H6v2z` |
| `content_copy` | `M16 1H4c-1.1 0-2 .9-2 2v14h2V3h12V1zm3 4H8c-1.1 0-2 .9-2 2v14c0 1.1.9 2 2 2h11c1.1 0 2-.9 2-2V7c0-1.1-.9-2-2-2zm0 16H8V7h11v14z` |
| `close` | `M19 6.41 17.59 5 12 10.59 6.41 5 5 6.41 10.59 12 5 17.59 6.41 19 12 13.41 17.59 19 19 17.59 13.41 12z` |
| `warning` | `M1 21h22L12 2 1 21zm12-3h-2v-2h2v2zm0-4h-2v-4h2v4z` |
| `search` | `M15.5 14h-.79l-.28-.27A6.471 6.471 0 0 0 16 9.5 6.5 6.5 0 1 0 9.5 16c1.61 0 3.09-.59 4.23-1.57l.27.28v.79l5 4.99L20.49 19l-4.99-5zm-6 0C7.01 14 5 11.99 5 9.5S7.01 5 9.5 5 14 7.01 14 9.5 11.99 14 9.5 14z` |
| `add` | `M19 13h-6v6h-2v-6H5v-2h6V5h2v6h6v2z` |
| `expand_more` | `M7.41 8.59 12 13.17l4.59-4.58L18 10l-6 6-6-6 1.41-1.41z` |
| `exit_to_app` | `M10.09 15.59 11.5 17l5-5-5-5-1.41 1.41L12.67 11H3v2h9.67l-2.58 2.59zM19 3H5a2 2 0 0 0-2 2v4h2V5h14v14H5v-4H3v4a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V5a2 2 0 0 0-2-2z` |

### 4.2 Verifying it (mandatory)

`file://` is blocked by policy in this environment (`ERR_BLOCKED_BY_ADMINISTRATOR`). Serve it:

```bash
cd /workspace/tmp/doc && nohup node -e "
const http=require('http'),fs=require('fs'),p=require('path');
http.createServer((q,r)=>{const f=p.join('/workspace/tmp/doc',decodeURIComponent(q.url.split('?')[0]));
 fs.readFile(f,(e,d)=>{e?(r.writeHead(404),r.end()):(r.writeHead(200,{'Content-Type':'text/html; charset=utf-8'}),r.end(d))})
}).listen(8899,'127.0.0.1');" > /tmp/mockup-server.log 2>&1 &
```

Then drive it with `browser_run_code_unsafe` and **assert values, do not just screenshot**:

```js
async (page) => {
  await page.setViewportSize({ width: 1600, height: 820 });
  await page.goto('http://127.0.0.1:8899/<TICKET>-mockup.html');
  await page.waitForLoadState('networkidle');
  await page.screenshot({ path: '/workspace/tmp/screenshots/mockup-01-<state>.png' });
  await page.locator('<the new control>').first().click();
  return {                                   // one key per AC with a checkable outcome
    panelHidden: await page.locator('#alertPanel').isHidden(),
    filterValue: await page.locator('#filterInput').inputValue(),
    rows:        await page.locator('#evcBody tr').count()
  };
}
```

Screenshots go to `/workspace/tmp/screenshots/mockup-NN-<state>.png`, numbered in reading order, and
are listed in the story as a table. While iterating, check with text assertions; regenerate all screenshots
once after the **last** edit, before handing over — a stale screenshot showing a bug you already fixed
destroys the reviewer's trust. Do not read the images back unless the user asks.

---

## 5. Writing the story

### Skeleton

> Superseded for structure and length by the `neos-story` skill (short story, essentials first,
> investigation in `analysis.md`). The skeleton below lists the topics; the skill decides where they go.

```
# <KEY> — <Title>
<metadata table: project, component, type, epic, sprint, priority, reporter, mockup>
## User story          As / when / I want / so that
## Context             what exists today, what changes, why
## Scope               In scope · Out of scope
## UX specification    element → spec table + screenshot table
## Behaviour rules     resolved open questions (reviewer → reporter)
## Acceptance criteria AC-1..N, one line each, one behaviour each
## Happy path          numbered, the reviewer's own flow if provided
## Test cases          TC-01..N table
## Technical notes     area / file:line / note
## Definition of Done
```

### Rules

| Rule | Detail |
|------|--------|
| **One behaviour per AC** | If an AC needs "and also", split it. |
| **One line per AC** | Present tense, user-observable outcome. Add `Given` / `When` / `Then` only when the starting state changes the outcome. |
| **Number everything** | `AC-n`, `TC-nn`. Referenced by review comments and test names. |
| **Mine the comments** | Every reviewer question becomes a row in *Behaviour rules* with the reporter's answer. |
| **Keep rejected ACs visible** | A proposed AC ruled non-applicable stays, with the reason ("no sort on EVC View"). Deleting it invites the reviewer to raise it again. |
| **Add the missing ACs** | Reviewers list what breaks; they rarely list *restore* and *refresh*. Systematically ask: what clears it? what happens on refresh? what if two tabs? does it persist? |
| **Out of scope is a feature** | It is what stops scope creep in refinement. |
| **Technical notes are evidence, not design** | `file:line` + one sentence. Flag the single most expensive constraint explicitly. |
| **Language** | Story, mockup and all files in **English**. Chat follows the user's language. |
| **No AI attribution** | Nothing in the story, commits or MR hints at how it was produced. |

### AC checklist per NEOS story

- [ ] Nominal case
- [ ] Disabled / unavailable case (and what stays enabled next to it)
- [ ] Replaces vs combines with existing state
- [ ] Empty result case
- [ ] Undo / clear / restore
- [ ] Multi-tab: which one is affected, what the others do
- [ ] Auto-refresh interaction (NEOS views refresh on a timer)
- [ ] Persistence: does the preset / favourite change? Usually the answer must be **no**
- [ ] Labels and column order, if the ticket touches them

---

## 6. Deliverables & naming

| Artifact | Path |
|----------|------|
| Story | `/workspace/tmp/doc/<KEY>-story.md` |
| Mockup | `/workspace/tmp/doc/<KEY>-mockup.html` |
| Screenshots | `/workspace/tmp/screenshots/mockup-NN-<state>.png` |

---

## 7. Ready-to-use prompt

> Copy from here, fill `<TICKET KEY>` and `<what the ticket is about>`, attach the Jira HTML/PDF export.

```
Context: NEOS Web (Angular 11 SPA). I need a design deliverable for <TICKET KEY>, attached.

Produce two artifacts, following /workspace/tmp/doc/NEOS-story-and-mockup-playbook.md:

1. /workspace/tmp/doc/<TICKET KEY>-mockup.html
   - Self-contained HTML/CSS/JS, no external asset, Material icons as inline SVG.
   - Design tokens read from the NEOS Web source (clone apps/neos/tmp-web over HTTPS with
     $GITLAB_TOKEN — the repo catalog entry apps/neos/web is stale). Do not guess a colour:
     quote the .scss file each token comes from in a CSS comment.
   - Reproduce the real screen chrome: toolbar, entity tab strip, criteria panel, results grid,
     and whatever the ticket touches. Reuse the data from the ticket screenshots.
   - Interactive: the flow described by the ticket must actually run in the browser.
   - A harness bar on top (visually outside the app) with one radio per scenario, including the
     edge cases, plus an annotations toggle. Purple callouts on what the ticket changes.

2. /workspace/tmp/doc/<TICKET KEY>-story.md
   - Sections: metadata, user story, context, scope (in/out), UX specification, behaviour rules
     (every reviewer question answered), acceptance criteria one line each, numbered AC-n, happy path,
     test cases TC-nn, technical notes with file:line evidence, definition of done.
   - Fold every ticket comment into the story. Keep ruled-out ACs with the reason.
   - Run the AC checklist from the playbook §5 — especially clear/restore, auto-refresh, multi-tab
     and "the preset must not be saved".

Verification (mandatory): serve the mockup over local HTTP (file:// is blocked), drive it with
Playwright, assert one value per checkable AC, and save numbered screenshots to
/workspace/tmp/screenshots/. Report the assertion results in a table.

Flag any ticket requirement that the current NEOS components cannot satisfy without an extension,
with the file:line that proves it.
```

---

## 8. Worked example

`NEOSAM-5216-story.md` + `NEOSAM-5216-mockup.html` in this directory. The technical note that
mattered there — `iconWithTextNumber` supports a single icon and a single click handler
(`table-generator/models/models.ts:232-270`), so a second row action requires extending the column
type — was the actual cost of the story, and it came out of reading the component, not the ticket.
Look for that kind of constraint in every NEOS story.
