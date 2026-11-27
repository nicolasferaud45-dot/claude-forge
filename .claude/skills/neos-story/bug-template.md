# <KEY> — <What is broken, in user terms>

| Status | Journey | Labels | Severity | Env | Code read at |
|--------|---------|--------|----------|-----|--------------|
| Draft · Ready · In dev · Done | J_ <name>, step _ | ui-change / backend-logic / api-change | Blocker · Major · Minor | <env + version> | <repo>@<sha> |

<!-- ESSENTIALS: enough to reproduce, judge and prioritise. Target ≤ 40 lines above the rule. -->

## Scenario
Environment: <env, version/build, browser if UI> · User: <role>
Test data: <records, IDs, accounts, payloads needed to reproduce>

1. <starting from a known state>
2. <action>
3. <action>

## Actual result
<what happens — screenshots or log lines if they help>

## Expected result
<what should happen — observable, one or two lines>

## Impact
- Who: <users / roles affected, volume>
- Frequency: <always / intermittent — when>
- Workaround: <yes, how / none>
- Risk: <business consequence, linked incidents>

## Since when
<last version where it worked → first version where it fails; date first reported. "Unknown" is a valid answer.>

---

## For developers

### Probable causes / technical details
| # | Cause | Evidence (`file:line`, commit, log) | Confidence |
|---|-------|-------------------------------------|------------|
| 1 | | | verified / inferred / NOT checked |

### Proposed directions (PO, non-binding — the developer decides)
- <lead — delete the section if none>

### Test cases
| # | Scenario | Expected | Level (suggested) |
|---|----------|----------|-------------------|
| TC01 | <the scenario above> | <the expected result> | unit / API / E2E / manual |
