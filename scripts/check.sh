#!/usr/bin/env bash
# Consistency and efficiency checks for claude-forge. Run before every commit (a Claude Code hook in
# .claude/settings.json runs it automatically on `git commit`). Exit 1 on any failure.
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"; cd "$ROOT"
FAIL=0; fail() { echo "FAIL  $*"; FAIL=1; }; ok() { echo "ok    $*"; }
fm() { awk 'NR==1&&/^---$/{f=1;next} f&&/^---$/{exit} f' "$1"; }   # frontmatter of a markdown file
key() { fm "$1" | sed -n "s/^$2: *//p" | head -1; }

# 1. Agents: every one declares model, effort and a tool allowlist with valid values.
for a in .claude/agents/*.md; do
  n=$(basename "$a" .md)
  [ "$(key "$a" name)" = "$n" ] || fail "$a: name must be $n"
  [ -n "$(key "$a" description)" ] || fail "$a: description missing"
  [ -n "$(key "$a" tools)" ] || fail "$a: tools allowlist missing (least privilege)"
  case "$(key "$a" model)" in haiku|sonnet|opus|fable) ;; *) fail "$a: model must be haiku|sonnet|opus|fable";; esac
  case "$(key "$a" effort)" in low|medium|high|xhigh|max) ;; *) fail "$a: effort must be low..max";; esac
  grep -q '^## Context budget' "$a" || grep -q 'never read\|Never read' "$a" || fail "$a: no context budget / noise rules"
done
ok "agents: model, effort, tools, context budget"

# 2. Read-only agents cannot write.
for a in forge-scout forge-reviewer forge-security forge-ux neos-code-scout neos-doc-scout neos-delivery-check neos-story-critic neos-proposal-check; do
  key ".claude/agents/$a.md" tools | grep -qE '\b(Edit|Write)\b' && fail "$a: read-only agent has Edit/Write"
done
ok "read-only agents have no Edit/Write"

# 3. Skills and commands: description present; effort/model values valid when set.
for f in .claude/skills/*/SKILL.md .claude/commands/*.md; do
  [ -n "$(key "$f" description)" ] || fail "$f: description missing"
  e=$(key "$f" effort); [ -z "$e" ] || case "$e" in low|medium|high|xhigh|max) ;; *) fail "$f: bad effort $e";; esac
  m=$(key "$f" model);  [ -z "$m" ] || case "$m" in haiku|sonnet|opus|fable|inherit) ;; *) fail "$f: bad model $m";; esac
done
for f in .claude/commands/*.md; do
  [ -n "$(key "$f" model)" ] && [ "$(key "$f" context)" != fork ] \
    && fail "$f: model override without context: fork (the prompt cache is per model: mid-session it re-reads the whole conversation uncached)"
done
ok "skills/commands frontmatter"

# 4. Files a skill points to exist (backticked relative paths).
for s in .claude/skills/*/SKILL.md; do
  d=$(dirname "$s")
  grep -oE '`(\.\./[a-z-]+/)?(references|examples)/[^` ]*`|`[a-z-]+-template\.md`|`\.\./[a-z-]+/[a-z-]+-template\.md`' "$s" | tr -d '`' | sort -u |
  while read -r p; do [ -e "$d/$p" ] || echo "FAIL  $s -> $p does not exist"; done
done | tee /tmp/forge-check-links.$$ ; [ -s /tmp/forge-check-links.$$ ] && FAIL=1; rm -f /tmp/forge-check-links.$$
ok "skill references resolve"

# 5. Commands: a French and a Spanish name each, no clash, documented in all three languages, and proposed
#    by the PO CLAUDE.md (the user gets the command to type when the action fits), and grouped in the guide.
I18N=.claude/i18n/commands.tsv; ids=$(ls .claude/commands/ | sed 's/\.md$//')
BUILTIN=" help clear resume review init config model compact cost memory status agents bug doctor login logout permissions hooks mcp plugin context export exit "
for n in $ids; do
  grep -q "/$n" README.md || fail "README does not mention /$n"
  grep -q "/$n" templates/po-project/CLAUDE.md || fail "PO CLAUDE.md never proposes /$n"
  grep -q "\"$n\"" .claude/hooks/po-guide.py || fail "po-guide.py: /$n in no guide stage"
  for l in fr es; do
    name=$(awk -F'\t' -v l=$l -v i="$n" '$1==l && $2==i {print $3}' "$I18N")
    [ -n "$name" ] || { fail "$I18N: no $l name for /$n"; continue; }
    grep -q "/$name" README.md || fail "README does not mention /$name ($l for /$n)"
  done
done
grep -v '^#' "$I18N" | awk -F'\t' 'NF!=5 {print "FAIL  " FILENAME ": not 5 tab-separated columns: " $0}' FILENAME="$I18N" | grep . && FAIL=1
for n in $(grep -v '^#' "$I18N" | cut -f2 | sort -u); do echo " $ids " | tr '\n' ' ' | grep -q " $n " || fail "$I18N: /$n has no command file"; done
for l in fr es; do [ -z "$(grep "^$l	" "$I18N" | cut -f3 | sort | uniq -d)" ] || fail "$I18N: duplicate $l name"; done
for n in $ids $(grep -v '^#' "$I18N" | cut -f3); do case "$BUILTIN" in *" $n "*) fail "/$n clashes with a Claude Code built-in";; esac; done
for n in $(grep -v '^#' "$I18N" | awk -F'\t' '$2!=$3 {print $3}'); do echo " $ids " | tr '\n' ' ' | grep -q " $n " && fail "/$n is both a localized name and another command's id (rename chain)"; done
ok "commands: fr/es names, no clash, documented, proposed by CLAUDE.md, in the guide"

# 6. Size budgets (every line here is paid on each use).
lines() { wc -l < "$1" | tr -d ' '; }
[ "$(lines .claude/skills/neos-story/story-template.md)" -le 70 ] || fail "story template > 70 lines"
[ "$(lines .claude/skills/neos-epic/epic-template.md)" -le 60 ] || fail "epic template > 60 lines (PM altitude)"
[ "$(lines .claude/skills/neos-story/technical-story-template.md)" -le 45 ] || fail "technical story template > 45 lines (it must stay light)"
for e in .claude/skills/neos-story/examples/*story*.md; do case "$e" in *analysis*) continue;; esac
  [ "$(lines "$e")" -le 120 ] || fail "$e > 120 lines (story hard limit)"; done
[ "$(lines templates/po-project/CLAUDE.md)" -le 160 ] || fail "PO CLAUDE.md > 160 lines (loaded every session)"
for s in .claude/skills/*/SKILL.md; do [ "$(lines "$s")" -le 200 ] || fail "$s > 200 lines"; done
ok "size budgets"

# 7. Known invariants.
grep -q '\.forge/runs/' .claude/skills/forge/SKILL.md || fail "forge SKILL must ignore .forge/runs/ only (lessons are committed)"
grep -q 'neos-code-scout' .claude/skills/neos-story/SKILL.md || fail "neos-story must delegate code search to neos-code-scout"
grep -q 'neos-code-scout' .claude/skills/neos-epic/SKILL.md || fail "neos-epic must delegate code search to neos-code-scout"
for f in .claude/skills/neos-story/SKILL.md .claude/skills/neos-epic/SKILL.md templates/po-project/CLAUDE.md; do
  grep -qi 'defaults, not a cage' "$f" || fail "$f: lost the 'defaults, not a cage' principle (explicit request wins)"
  grep -qi "don't start implementing\|do not start implementing\|do not start writing production code" "$f" || fail "$f: lost the default 'PO does not implement on its own initiative'"
done
grep -niE 'hard limit|Decline \(read-only\)|`LIMIT` or sampling|belongs to (a|the) developer|not used in this workspace|never (to )?code\b|no code is written|after every answer|End every turn' \
  .claude/skills/neos-*/SKILL.md .claude/commands/*.md templates/po-project/CLAUDE.md && fail "restrictive or boilerplate wording is back (see lines above)"
grep -q 'code-level detail only when' .claude/skills/neos-story/SKILL.md && grep -q 'code-level detail only when' .claude/skills/neos-epic/SKILL.md \
  || fail "PO direction depth must read the same in both skills"
grep -qE '^- \*\*AC-[0-9]+\*\*.*(technicalBaseId|mappedBy|@[A-Z])' .claude/skills/neos-story/examples/*.md && fail "an example AC prescribes a solution"
head -3 templates/po-project/CLAUDE.md | grep -q 'forge-po-template: v' || fail "PO CLAUDE.md template lost its version marker (install.sh upgrade warning)"
for f in .claude/skills/neos-story/SKILL.md .claude/skills/neos-epic/SKILL.md templates/po-project/CLAUDE.md; do
  grep -q 'non-binding' "$f" || fail "$f: PO directions must be labelled non-binding (the developer decides)"; done
for f in .claude/skills/neos-story/analysis-template.md .claude/skills/neos-epic/analysis-template.md; do
  grep -q '^## Hypotheses' "$f" || fail "$f: Hypotheses section (PO-run read-only queries) missing"; done
grep -q 'PO directions (non-binding)' .claude/agents/forge-analyst.md && grep -q 'PO directions (non-binding)' .claude/agents/forge-architect.md \
  || fail "forge analyst/architect must carry PO directions to the decision"
grep -q 'at most 3 per message' .claude/skills/neos-story/SKILL.md && grep -q 'at most 4 calls in parallel' .claude/skills/neos-epic/SKILL.md \
  || fail "PO skills lost the per-message cap on neos-code-scout calls (token discipline)"
for f in .claude/skills/neos-story/SKILL.md .claude/skills/neos-epic/SKILL.md templates/po-project/CLAUDE.md; do
  grep -q 'never inside a numbered list' "$f" || fail "$f: question numbering rule (Q1, Q2… never in a numbered list) missing"; done
grep -q 'Challenge the request' .claude/skills/neos-epic/SKILL.md && grep -q 'Challenge the request' .claude/skills/neos-story/SKILL.md \
  && grep -q '^7. \*\*Fit\*\*' .claude/agents/forge-analyst.md && grep -q 'Does it fit the product' .claude/agents/forge-critic.md \
  && grep -q '^6. \*\*Fit\*\*' .claude/agents/neos-story-critic.md \
  || fail "every request is challenged (integrate, merge, NEOS logic) by the PO kit and by forge"
grep -q 'Widen the solution space' .claude/skills/neos-epic/SKILL.md && grep -q 'optimise · restructure · rethink · generalise' .claude/skills/neos-epic/epic-template.md \
  && grep -q 'Solution space' .claude/agents/neos-story-critic.md && grep -q 'too narrow for the outcome' .claude/agents/forge-critic.md \
  || fail "epics must widen the PM's solution (optimise, restructure, rethink, generalise) and forge must challenge a narrow plan"
grep -q '^## Token discipline' templates/po-project/CLAUDE.md || fail "PO CLAUDE.md lost its Token discipline section"
grep -q 'neos-doc-scout' templates/po-project/CLAUDE.md && grep -q 'neos-doc-scout' .claude/skills/neos-story/SKILL.md \
  || fail "PO kit must hand batches of documents to neos-doc-scout"
grep -q 'never in `.sbxw-artifacts/`' templates/po-project/CLAUDE.md || fail "PO CLAUDE.md lost the rule: ticket files stay in their folder, not .sbxw-artifacts/ (sbxw hook redirect)"
grep -q 'INDEX.md' templates/po-project/CLAUDE.md || fail "session start must read INDEX.md, not every story"
for f in .claude/agents/forge-judge.md .claude/agents/neos-delivery-check.md; do
  grep -q 'confidence: HIGH | MEDIUM | LOW' "$f" && grep -q '| AC | Verdict | Delivered in (file:line) | Proven by test | Recette |' "$f" \
    || fail "$f: recette plan format differs between the forge judge and the PO's delivery check"; done
for f in .claude/skills/neos-story/story-template.md .claude/skills/neos-story/bug-template.md; do
  grep -q '| # | Scenario | Expected | Level (suggested) |' "$f" || fail "$f: test cases lost their suggested level column"; done
grep -q 'never E2E to make up' .claude/agents/forge-architect.md && grep -q 'Never E2E to make up' .claude/agents/forge-tester.md \
  && grep -q 'never E2E to make up' .claude/skills/neos-story/references/ux-playbook.md || fail "test pyramid rule (no E2E for a missing unit test) must read the same in architect, tester and UX playbook"
grep -q 'OTHER_REPO' .claude/agents/forge-tester.md && grep -q 'OTHER_REPO' .claude/skills/forge/SKILL.md || fail "E2E tests in another repo must be reported (tester OTHER_REPO -> forge report)"
grep -q 'neos-playwright' .claude/commands/check-delivery.md && grep -q 'tests not run' .claude/agents/neos-delivery-check.md \
  || fail "delivery check must read the E2E repository and say when tests were not run"
grep -q 'Future consideration' templates/po-project/CLAUDE.md && grep -q 'Future consideration' .claude/commands/end-story.md \
  && grep -q 'Future consideration' .claude/skills/neos-story/SKILL.md || fail "set-aside items (Future consideration) must be recalled at end of story with their command"
grep -q 'neos-story-critic' .claude/commands/story-review.md && grep -q '/story-review' templates/po-project/CLAUDE.md \
  || fail "the devil's advocate review must run in the independent neos-story-critic agent and be proposed before Ready"
grep -q 'Ready, not perfect' .claude/agents/neos-story-critic.md && grep -q '^## Settled' .claude/agents/neos-story-critic.md \
  && grep -q 'Round 3 and later' .claude/agents/neos-story-critic.md && grep -q 'Recommended answer' .claude/agents/neos-story-critic.md \
  && grep -q 'Known uncertainties' .claude/commands/story-review.md && grep -q 'Known uncertainties' .claude/skills/neos-story/story-template.md \
  && ! grep -q 'Assume there is a problem' .claude/agents/neos-story-critic.md \
  || fail "story critic must converge: Ready-not-perfect bar, settled points, narrowing rounds, recommended answers, side notes"
for s in neos-story neos-epic; do grep -q '^user-invocable: false' ".claude/skills/$s/SKILL.md" \
  || fail "$s skill must stay out of the / menu (user-invocable: false): the commands start the work"; done
[ ! -e .claude/commands/tech-story.md ] && grep -q 'technical' .claude/commands/new-story.md \
  || fail "light technical stories are a kind of /new-story, not a separate command"
for w in '| Status | Priority | Appetite |' '**No-gos:**' '## Impacts on scope' '## Expected from the feature lead' '## Test focus (Definition of Done'; do
  grep -qF "$w" .claude/skills/neos-epic/epic-template.md || fail "epic template lost the PM frame: $w"; done
grep -q 'Keep the altitude' .claude/skills/neos-epic/SKILL.md && grep -q 'only when the PM asks' .claude/skills/neos-epic/SKILL.md \
  && grep -q 'epic_code_detail' .claude/skills/neos-story/scripts/story_metrics.py \
  && grep -q 'frame_missing' .claude/skills/neos-story/scripts/story_metrics.py && grep -q '"test focus"' .claude/skills/neos-story/scripts/story_metrics.py \
  && grep -q 'Test focus' .claude/agents/neos-proposal-check.md && grep -q 'score_altitude' .claude/commands/measure-story.md \
  && grep -q 'neos-proposal-check' .claude/commands/check-proposal.md && grep -q 'Go | Rework | Hold | Stop' .claude/agents/neos-proposal-check.md \
  && grep -q 'proposal_appetite_ratio' .claude/commands/metrics-review.md \
  || fail "epics: PM altitude (rule, deep pass on request, code-detail measure) and measured (frame, judge altitude, proposal check, monthly review)"
python3 -m json.tool evals/po/evals.json >/dev/null 2>&1 && bash -n scripts/eval-po.sh \
  && python3 evals/po/grade.py evals/po/evals.json proposal-check-finds-breaches evals/po/fixture .claude/skills/neos-story/scripts/story_metrics.py >/dev/null \
  && [ -z "$(python3 -I .claude/skills/neos-story/scripts/story_metrics.py evals/po/fixture/epics/NEOSAM-8000-transmission-templates --brief)" ] \
  && grep -q '^## Detail level' .claude/skills/neos-story/SKILL.md && grep -q '| Detail |' .claude/skills/neos-story/story-template.md \
  && grep -q 'detail_level' .claude/commands/metrics-review.md && grep -q 'detail level' .claude/commands/new-story.md \
  || fail "PO evals (evals.json, runner, grader, clean fixture epic) or story detail level (skill, template, /new-story, monthly review)"
ok "invariants"

# 8. Installer: syntax + the four modes in throwaway dirs.
bash -n install.sh || fail "install.sh syntax"
T=$(mktemp -d); trap 'chmod -R u+w "$T" 2>/dev/null; rm -rf "$T"' EXIT
mkdir -p "$T/po" "$T/neos" "$T/plain" "$T/home/.claude/skills"
./install.sh --po "$T/po" >/dev/null || fail "install --po failed"
for f in CLAUDE.md CONTEXT.md .gitignore .claude/settings.json .claude/agents/neos-code-scout.md .claude/agents/neos-doc-scout.md \
         .claude/skills/neos-story/SKILL.md .claude/skills/neos-epic/SKILL.md .claude/commands/nouvel-epic.md \
         .claude/hooks/story-metrics.sh .claude/hooks/session-guard.sh .claude/commands/mesure-story.md \
         .claude/commands/aide.md .claude/hooks/po-guide.py .claude/skills/neos-story/technical-story-template.md \
         .claude/commands/verifier-livraison.md .claude/agents/neos-delivery-check.md .claude/commands/verifier-proposition.md .claude/agents/neos-proposal-check.md .claude/forge/change_risk.py; do
  [ -e "$T/po/$f" ] || fail "install --po: missing $f"; done
python3 -m json.tool "$T/po/.claude/settings.json" >/dev/null 2>&1 || fail "install --po: settings.json is not valid JSON"
grep -q 'Edit(./source/\*\*)' "$T/po/.claude/settings.json" || fail "install --po: source/ not read-only"
grep -q 'story-metrics.sh' "$T/po/.claude/settings.json" || fail "install --po: measures hook not registered"
grep -q 'session-guard.sh' "$T/po/.claude/settings.json" || fail "install --po: session-guard hook not registered"
python3 -c 'import json,sys; h=json.load(open(sys.argv[1]))["hooks"]; sys.exit(not any("story-metrics" in x["command"] for e in h.get("SessionStart",[]) for x in e["hooks"]))' \
  "$T/po/.claude/settings.json" || fail "install --po: INDEX.md is not rebuilt at SessionStart"
grep -qx 'INDEX.md' "$T/po/.gitignore" || fail "install --po: generated INDEX.md must be git-ignored"
grep -qx 'metrics.csv merge=union' "$T/po/.gitattributes" 2>/dev/null || fail "install --po: metrics.csv union merge missing"
for f in .claude/skills/neos-story/SKILL.md .claude/skills/neos-epic/SKILL.md .claude/skills/neos-story/story-template.md \
         .claude/skills/neos-story/bug-template.md .claude/skills/neos-epic/epic-template.md .claude/agents/forge-analyst.md; do
  grep -q 'Proposed directions (PO, non-binding — the developer decides)' "$f" || fail "$f: directions heading differs"; done
[ -d "$T/po/source" ] || fail "install --po: source/ folder missing"
grep -q '.claude/forge/ux-playbook.md' .claude/skills/forge/SKILL.md || fail "forge SKILL does not look for the --neos playbook path"
awk '/^## 0\. Setup/{s=1} /^## 1\. Scout/{exit} s&&/Story input/{f=1} END{exit !f}' .claude/skills/forge/SKILL.md || fail "story input must be handled in Setup, before the scout"
./install.sh --neos "$T/neos" >/dev/null || fail "install --neos failed"
[ -e "$T/neos/CLAUDE.md" ] && fail "install --neos must not write CLAUDE.md"
[ -e "$T/neos/.claude/forge/ux-playbook.md" ] || fail "install --neos: UX playbook missing"
[ -e "$T/neos/.claude/skills/neos-story" ] && fail "install --neos must not install PO skills"
./install.sh "$T/plain" >/dev/null || fail "plain install failed"
[ -e "$T/plain/.claude/skills/neos-story" ] && fail "plain install must not add NEOS skills"
[ -e "$T/plain/.claude/forge/change_risk.py" ] || fail "plain install: forge change_risk.py missing (the judge's recette plan needs it)"
chmod a-w "$T/home/.claude/skills"
HOME="$T/home" ./install.sh --po >/dev/null || fail "read-only skills install failed"
grep -q 'story-metrics.sh' "$T/home/.claude/settings.json" 2>/dev/null || fail "global --po: measures hook not registered"
for c in neos-story neos-epic; do
  f="$T/home/.claude/commands/$c.md"; [ -e "$f" ] || { fail "fallback: $c command missing"; continue; }
  grep -nE '`(references|examples|scripts)/|\.\./neos-story/|(^|[ (`])(story|analysis|epic|questions|bug)-template\.md' "$f" | grep -v "$T" \
    && fail "fallback: $c keeps relative paths"
done
ok "installer: --po, --neos, plain, read-only fallback"

# 8b. One language per install: fr by default, nothing left in English, a switch removes the old language,
#     the choice is kept on re-install, and the guide shows on startup / clear / resume, not on compact.
[ "$(cat "$T/po/.claude/forge/lang" 2>/dev/null)" = fr ] || fail "install --po: default language is not fr"
leak_re="/($(echo $ids | tr ' ' '|'))([^A-Za-z0-9_-]|\$)"
grep -rnE --include="*.md" --include="*.sh" "$leak_re" "$T/po/CLAUDE.md" "$T/po/.claude/commands" "$T/po/.claude/skills" "$T/po/.claude/agents" "$T/po/.claude/hooks" \
  | head -5 | grep . && fail "install --po (fr): English command names left (lines above)"
for n in $ids; do [ -e "$T/po/.claude/commands/$n.md" ] && [ "$n" != "$(awk -F'\t' -v i="$n" '$1=="fr" && $2==i {print $3}' "$I18N")" ] \
  && fail "install --po (fr): English /$n installed"; done
mkdir -p "$T/lang"; ./install.sh --po --lang es "$T/lang" >/dev/null && ./install.sh --po --lang en "$T/lang" >/dev/null || fail "install --lang failed"
[ -e "$T/lang/.claude/commands/retomar.md" ] && fail "--lang en after es: Spanish commands left in the / menu"
[ -e "$T/lang/.claude/commands/resume-story.md" ] || fail "--lang en: /resume-story missing"
./install.sh --po "$T/lang" </dev/null >/dev/null; [ "$(cat "$T/lang/.claude/forge/lang")" = en ] || fail "re-install without --lang lost the chosen language"
mkdir -p "$T/lang/stories"
for src in startup clear resume; do
  printf '{"hook_event_name":"SessionStart","source":"%s"}' "$src" | CLAUDE_PROJECT_DIR="$T/lang" bash "$T/lang/.claude/hooks/story-metrics.sh" \
    | grep -q '"systemMessage".*/new-story' || fail "guide not shown on $src"; done
[ -z "$(printf '{"hook_event_name":"SessionStart","source":"compact"}' | CLAUDE_PROJECT_DIR="$T/lang" bash "$T/lang/.claude/hooks/story-metrics.sh")" ] \
  || fail "guide shown on compact (it must not interrupt)"
mkdir -p "$T/lang/stories/US-001-a"; printf '# US-001 — A\n' > "$T/lang/stories/US-001-a/story.md"
printf '## Future consideration\n\n- [ ] Bulk edit (story): asked\n- [x] Done one (bug) → BUG-001\n' > "$T/lang/stories/US-001-a/notes.md"
out=$(printf '{"hook_event_name":"SessionStart","source":"clear"}' | CLAUDE_PROJECT_DIR="$T/lang" bash "$T/lang/.claude/hooks/story-metrics.sh")
printf '%s' "$out" | grep -q '/new-story \\"Bulk edit\\"' || fail "guide does not recall a set-aside item with its command"
printf '%s' "$out" | grep -q 'Done one' && fail "guide recalls a set-aside item already started"
printf '%s' "$out" | grep -q 'Not Done: US-001' || fail "guide does not give Claude the not-Done list (it would read INDEX.md instead)"
ok "languages: fr default, no English leak, switch cleans up, choice kept, guide on startup/clear/resume only"

# 9. Story measures: script on the examples, and the hook end to end.
M="$T/measures"; mkdir -p "$M/stories/NEOSAM-1-ui" "$M/stories/ARIA-555-tech" "$M/.claude/skills"
cp .claude/skills/neos-story/examples/ui-story-event-picker.md "$M/stories/NEOSAM-1-ui/story.md"
cp .claude/skills/neos-story/examples/ui-story-event-picker-analysis.md "$M/stories/NEOSAM-1-ui/analysis.md"
cp .claude/skills/neos-story/examples/technical-story-ARIA-555.md "$M/stories/ARIA-555-tech/story.md"
SM=.claude/skills/neos-story/scripts/story_metrics.py
for d in NEOSAM-1-ui ARIA-555-tech; do
  out=$(python3 -I "$SM" "$M/stories/$d" --brief 2>&1) || fail "story_metrics.py crashed on example $d: $out"
  [ -z "$out" ] || fail "example $d does not meet the kit's own measures: $out"
done
cp -R .claude/skills/neos-story "$M/.claude/skills/"
printf '{"tool_name":"Write","tool_input":{"file_path":"%s"}}' "$M/stories/NEOSAM-1-ui/story.md" \
  | CLAUDE_PROJECT_DIR="$M" bash .claude/hooks/story-metrics.sh >/dev/null || fail "story-metrics hook failed"
grep -q '^NEOSAM-1,story' "$M/metrics.csv" 2>/dev/null || fail "story-metrics hook did not write metrics.csv"
grep -q '^- \[.*(stories/NEOSAM-1-ui/story.md)' "$M/INDEX.md" 2>/dev/null || fail "story-metrics hook did not write INDEX.md"
rm -f "$M/INDEX.md"; echo '{"hook_event_name":"SessionStart"}' | CLAUDE_PROJECT_DIR="$M" bash .claude/hooks/story-metrics.sh
[ -s "$M/INDEX.md" ] || fail "story-metrics hook did not rebuild INDEX.md at SessionStart"
mkdir -p "$M/bugs/NEOSAM-9001-pass"; cp .claude/skills/neos-story/examples/bug-NEOSAM-9001.md "$M/bugs/NEOSAM-9001-pass/bug.md"
out=$(python3 -I "$SM" "$M/bugs/NEOSAM-9001-pass" --brief 2>&1) || fail "story_metrics.py crashed on the example bug: $out"
[ -z "$out" ] || fail "example bug does not meet the kit's own measures: $out"
G="$T/guard"; mkdir -p "$G"
printf '%s\n' '{"type":"assistant","message":{"usage":{"input_tokens":5,"cache_read_input_tokens":150000}}}' > "$G/t.jsonl"
out=$(printf '{"session_id":"chk%s","transcript_path":"%s"}' "$$" "$G/t.jsonl" | TMPDIR="$G" bash .claude/hooks/session-guard.sh)
printf '%s' "$out" | grep -q 'Session guard' || fail "session-guard hook did not warn past the threshold"
out=$(printf '{"session_id":"chk%s","transcript_path":"%s"}' "$$" "$G/t.jsonl" | TMPDIR="$G" bash .claude/hooks/session-guard.sh)
[ -z "$out" ] || fail "session-guard hook warned twice for the same level"
ok "story measures: examples clean (stories and bug), hook writes metrics.csv; session-guard warns once"

# 10. Change risk script: a risky file is rated high, forge snapshot mode works, the index is untouched.
R="$T/risk"; mkdir -p "$R/src/main/java/a" "$R/target/site/jacoco"
( cd "$R" && git init -q -b main && git config user.email c@c && git config user.name c
  printf 'class BookingService {\n}\n' > src/main/java/a/BookingService.java
  for i in 1 2 3 4 5; do echo "class U$i { BookingService s; }" > "src/main/java/a/U$i.java"; done
  git add -A && git commit -qm init && echo '// x' >> src/main/java/a/BookingService.java && git commit -qam "fix: booking"
  git checkout -q -b feature && printf 'class BookingService {\n int a;\n int b;\n}\n' > src/main/java/a/BookingService.java && git commit -qam feat )
printf '<report><package name="a"><sourcefile name="BookingService.java"><line nr="2" mi="1" ci="0"/><line nr="3" mi="1" ci="0"/></sourcefile></package></report>' > "$R/target/site/jacoco/jacoco.xml"
CR=.claude/skills/forge/change_risk.py
python3 -I "$CR" --repo "$R" --base main --head feature | grep -q '^| high | src/main/java/a/BookingService.java' \
  || fail "change_risk.py: a used, previously fixed, untested, uncovered file is not rated high"
echo 'class N {}' > "$R/src/main/java/a/N.java"
t1=$(cd "$R" && GIT_INDEX_FILE="$R/.git/forge-index" git add -A && GIT_INDEX_FILE="$R/.git/forge-index" git write-tree)
python3 -I "$CR" --repo "$R" --base "$(git -C "$R" rev-parse 'HEAD^{tree}')" --head "$t1" --two-dot --history HEAD | grep -q 'N.java' \
  || fail "change_risk.py: forge snapshot mode (tree ids) misses an uncommitted file"
[ -z "$(git -C "$R" diff --cached --name-only)" ] || fail "change_risk.py touched the user's index"
ok "change risk: high-risk file rated high, snapshot mode, read-only"

# 10b. AWS Quick build: builds in every language, frontmatter within Quick's limits, every module and
#      companion file present, no "/command" left, agent instructions <= 50,000 chars, guide runs from .neos-po/.
Q="$T/quick"
for l in fr en es; do python3 scripts/build-quick.py --lang "$l" --out "$Q/$l" >/dev/null || fail "build-quick.py --lang $l fails"; done
QS="$Q/fr/neos-po/skills/neos-po"
if [ -f "$QS/SKILL.md" ]; then
  python3 - "$Q" <<'PY' || FAIL=1
import pathlib, re, sys
q, bad = pathlib.Path(sys.argv[1]), []
for lang in ("fr", "en", "es"):
    s = q / lang / "neos-po/skills/neos-po"
    text = (s / "SKILL.md").read_text(encoding="utf-8")
    fm = text.split("---")[1]
    name = re.search(r"^name: (.*)$", fm, re.M).group(1)
    desc = re.search(r'^description: "(.*)"$', fm, re.M).group(1)
    if len(name) > 64 or len(desc) > 1024: bad.append(f"{lang}: name > 64 or description > 1024 chars")
    if "{{" in text: bad.append(f"{lang}: placeholder left in SKILL.md")
    if len(text) > 16000: bad.append(f"{lang}: SKILL.md > 16,000 chars (read at every start)")
    for p in re.findall(r"`(modules/[\w.-]+\.md)`", text) + ["neos-story/MODULE.md", "neos-epic/MODULE.md"]:
        if not (s / p).is_file(): bad.append(f"{lang}: {p} missing")
    ids = [l.split("\t")[0] for l in (s / "scripts/commands.tsv").read_text(encoding="utf-8").splitlines()]
    rx = re.compile(r"(?<![\w./-])/(" + "|".join(map(re.escape, ids)) + r")(?![\w-])")
    for f in list(s.rglob("*.md")) + list((q / lang / "agents").glob("*.md")):
        if lang != "en" and rx.search(f.read_text(encoding="utf-8")): bad.append(f"{lang}: /command left in {f.name}")
    for f in (q / lang / "agents").glob("*.md"):
        body = f.read_text(encoding="utf-8").split("paste everything below this line", 1)[-1]
        if len(body) > 50000: bad.append(f"{lang}: {f.name} instructions > 50,000 chars")
    if len(list((q / lang / "agents").glob("*.md"))) != 4: bad.append(f"{lang}: not 4 agents")
    for p in ("scripts/story_metrics.py", "scripts/po-guide.py", "scripts/change_risk.py", "scripts/commands.tsv"):
        if not (s / p).is_file(): bad.append(f"{lang}: {p} missing")
for b in bad: print("FAIL  quick build: " + b)
sys.exit(1 if bad else 0)
PY
  W="$T/quickws"; mkdir -p "$W/stories/US-001-x" "$W/.neos-po"; cp "$QS"/scripts/* "$W/.neos-po/"
  cp .claude/skills/neos-story/examples/ui-story-event-picker.md "$W/stories/US-001-x/story.md"
  ( cd "$W" && python3 -I .neos-po/story_metrics.py --index --root . >/dev/null && python3 -I .neos-po/po-guide.py --quick .neos-po --short ) \
    | grep -q '^  reprendre US-001' || fail "quick: guide from .neos-po/ does not list the story with its fr command"
  ok "quick build: fr/en/es, limits, modules, no /command, agents, guide from .neos-po/"
else fail "quick build: no SKILL.md"; fi

# 11. Code map.
if command -v node >/dev/null && [ -f /home/agent/.sbxw/codemap/check-codemap.mjs ]; then
  if node /home/agent/.sbxw/codemap/check-codemap.mjs >/tmp/forge-codemap.$$ 2>&1; then ok "code map"
  else grep -A3 '^Errors' /tmp/forge-codemap.$$; fail "code map"; fi
  rm -f /tmp/forge-codemap.$$
else echo "skip  code map checker not available"; fi

[ "$FAIL" = 0 ] && echo "ALL CHECKS PASSED" || { echo "CHECKS FAILED"; exit 1; }
