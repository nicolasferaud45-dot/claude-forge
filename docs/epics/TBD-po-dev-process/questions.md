# Questions — PO and developer handoff

Log of the developers' questions and the PO's answers. One entry per question: who, date, status (`open` / `answered`), classification (PO decision, fact, developer decision), answer.

## Q1 — The PO's analysis narrows the solution

- **Who / date:** developer · 2026-12-11 · **Status:** answered (proposal sent, awaiting the developer's agreement)
- **Classification:** PO decision (what the PO hands over)
- **Question:** The Impact map (place → change → AC), the PO's suggested solutions and the suggested test levels condition the possible solution, even marked non-binding.
- **Answer:** Agreed: a label does not remove anchoring. The developer now gets `code-survey.md`, facts about today's code with no change and no AC per row; the Impact map stays with the PO. Directions only with evidence, and forge's architect drafts its own options before reading them. Test cases lose their level column.

## Q2 — Where do the PO's files live? (epic question 6)

- **Who / date:** PO · 2026-12-11 · **Status:** answered
- **Classification:** fact
- **Answer:** The developer reads Jira only. Files stay in the PO's repository; `analysis.md` and `notes.md` are never attached.
