#!/usr/bin/env python3
"""Automatic (deterministic) measures of a NEOS story or epic folder, and the metrics.csv journal.

Usage:
  story_metrics.py <folder>                      markdown summary
  story_metrics.py <folder> --json               JSON
  story_metrics.py <folder> --brief              only what needs attention (empty when all is fine)
  story_metrics.py <folder> --csv metrics.csv    also upsert the automatic columns of the folder's row
      [--set col=value ...]                      set other columns (scores, outcomes); "+1" increments
  story_metrics.py <folder> --snapshot-ready     record the ACs at Ready (to count later changes)
  story_metrics.py --index [--root .]            write INDEX.md: one line per story, bug and epic (llms.txt style)

Measures inform; they never block. Thresholds are the PO kit's defaults (see the neos-story skill).
"""
import argparse, csv, json, os, re, subprocess, sys
from datetime import date

COLUMNS = [
    "key", "kind", "status", "updated",
    # automatic
    "lines", "part1_lines", "ac_count", "ac_gherkin", "ac_long", "open_questions", "meta_missing",
    "solution_shaped_acs", "impact_rows", "not_checked", "acs_without_row", "paths_unresolved",
    "stale_commits", "hypotheses", "hypotheses_crosschecked", "corrections_po_right",
    "corrections_claude_right", "dev_questions", "ac_changed_after_ready", "bug_missing",
    "frame_missing", "epic_code_detail", "detail_level",
    # judge (1-5), written by /measure-story
    "score_testability", "score_comprehension", "score_coverage", "score_consistency", "score_ux", "score_altitude",
    # real outcomes, written by /story-outcome
    "ac_first_pass", "impacts_missed", "recette_bugs_missing_ac",
    # epics: the developer's proposal against the frame, written by /check-proposal
    "proposal_rounds", "proposal_acs_covered", "proposal_appetite_ratio", "proposal_nogo_breaches", "proposal_decision",
    "notes",
]
AUTO = set(COLUMNS[COLUMNS.index("lines"):COLUMNS.index("score_testability")])
AC_RE = re.compile(r"\*\*AC-(\d+)\b")
SOLUTION_RE = re.compile(r"@[A-Z]\w+|\b[a-z]\w*\(\)|\b\w+\.(java|ts|js|py|sql|xml)\b|mappedBy|JoinColumn|\bclass\s+[A-Z]")


def is_question(line):
    """A filled open question: `1. text`, `- text`, or `**Q1** text` (optionally bulleted); placeholders `<…>` excluded."""
    q = re.match(r"^\s*(?:-\s+)?\*\*Q\d+\*\*\s*(.*)$", line)
    if q:
        return bool(q.group(1).strip()) and not q.group(1).lstrip().startswith("<")
    return bool(re.match(r"^\s*(\d+\.|-)\s+[^<\s]", line))


def read(p):
    try:
        with open(p, encoding="utf-8") as f:
            return f.read()
    except OSError:
        return None


def section(text, title):
    """Lines of the '## title' section (until the next '## ')."""
    out, on = [], False
    for line in text.splitlines():
        if line.startswith("## "):
            if on:
                break
            on = line[3:].strip().lower().startswith(title.lower())
            continue
        if on:
            out.append(line)
    return out


def table_rows(lines):
    rows = [l for l in lines if l.strip().startswith("|")]
    return [r for r in rows[2:] if not re.fullmatch(r"\|[\s|:-]*\|?", r.strip())] if len(rows) > 2 else []


def git(repo, *args):
    try:
        return subprocess.run(["git", "-C", repo, *args], capture_output=True, text=True, timeout=30)
    except (OSError, subprocess.TimeoutExpired):
        return None


def measure(folder, root):
    m = {"key": os.path.basename(os.path.normpath(folder)).split("-")[0:2]}
    m["key"] = "-".join(m["key"])
    story = read(os.path.join(folder, "story.md"))
    epic = read(os.path.join(folder, "epic.md"))
    bug = read(os.path.join(folder, "bug.md"))
    doc = next((d for d in (story, epic, bug) if d is not None), None)
    if doc is None:
        sys.exit(f"no story.md, epic.md or bug.md in {folder}")
    m["kind"] = "story" if story is not None else "epic" if epic is not None else "bug"
    lines = doc.splitlines()
    m["lines"] = len(lines)
    rule = next((i for i, l in enumerate(lines) if re.fullmatch(r"-{3,}\s*", l)), None)
    m["part1_lines"] = rule if rule is not None else len(lines)
    part1 = "\n".join(lines[: m["part1_lines"]])

    # metadata table (first table of the file)
    first_table = [l for l in lines[:12] if l.strip().startswith("|")]
    meta = {}
    if len(first_table) >= 3:
        heads = [c.strip().lower() for c in first_table[0].strip("|").split("|")]
        vals = [c.strip() for c in first_table[2].strip("|").split("|")]
        meta = dict(zip(heads, vals))
    m["status"] = meta.get("status", "")
    m["detail_level"] = next((d for d in ("frame", "areas", "detailed") if meta.get("detail", "").strip().lower() == d), "")
    wanted = {"story": ["status", "journey", "labels"], "epic": ["status", "priority", "appetite", "feature lead"],
              "bug": ["status", "severity", "env"]}[m["kind"]]
    m["meta_missing"] = ";".join(k for k in wanted if not meta.get(k) or meta[k].startswith("<") or "·" in meta[k])

    # acceptance criteria
    ac_lines = [l for l in part1.splitlines() if AC_RE.search(l)] if m["kind"] == "story" else \
               [l for l in section(doc, "Acceptance criteria") if AC_RE.search(l)]
    ac_ids = sorted({int(AC_RE.search(l).group(1)) for l in ac_lines})
    m["ac_count"] = len(ac_ids)
    body = part1.splitlines() if m["kind"] == "story" else section(doc, "Acceptance criteria")
    texts, cur = [], None          # full text of each AC, wrapped continuation lines joined
    for l in body:
        if AC_RE.search(l):
            cur = [l.strip()]; texts.append(cur)
        elif cur is not None and (re.match(r"^\s{2,}\S", l) or re.match(r"^>\s*\S", l)) and not AC_RE.search(l):
            cur.append(l.strip())
        else:
            cur = None
    texts = [" ".join(t) for t in texts]
    m["ac_gherkin"] = sum(1 for t in texts if re.search(r"\bGiven\b.*\bThen\b", t, re.S))
    m["ac_long"] = ";".join(f"AC-{AC_RE.search(t).group(1)}" for t in texts if len(re.sub(r"[*`>]", "", t)) > 240)
    m["solution_shaped_acs"] = ";".join(f"AC-{AC_RE.search(l).group(1)}" for l in ac_lines if SOLUTION_RE.search(l))
    if m["kind"] == "epic":     # PM altitude: code detail outside the PM's non-binding directions
        dirs = set(section(doc, "Proposed directions (PO, non-binding — the developer decides)"))
        m["epic_code_detail"] = sum(1 for l in doc.splitlines() if l not in dirs and
                                    (SOLUTION_RE.search(l) or re.search(r"\w\.\w+:\d+", l)))
        filled = lambda ls: [l for l in ls if l.strip() and "<" not in l and not set(l.strip()) <= set("|-: ")]
        frame = {"problem": filled(section(doc, "Problem")), "direction": filled(section(doc, "Direction")),
                 "signal": [l for l in filled(section(doc, "Direction")) if "know it when" in l.lower()],
                 "no-gos": [l for l in filled(section(doc, "Scope frame")) if "no-go" in l.lower()],
                 "constraints": filled(section(doc, "Constraints")),
                 "impacts on scope": filled(section(doc, "Impacts on scope"))[1:],
                 "test focus": filled(section(doc, "Test focus"))}
        m["frame_missing"] = ";".join(k for k, v in frame.items() if not v)
    oq = section(doc, "Open questions") or section(doc, "Questions for the developer" if m["kind"] == "epic" else "\0")
    m["open_questions"] = sum(1 for l in oq if is_question(l))

    # analysis: impact map, freshness, hypotheses
    analysis = read(os.path.join(folder, "analysis.md")) or ""
    rows = table_rows(section(analysis, "Impact map"))
    m["impact_rows"] = len(rows)
    m["not_checked"] = sum(1 for r in rows if "NOT checked" in r)
    covered = {int(x) for r in rows for x in re.findall(r"AC-(\d+)", r)}
    m["acs_without_row"] = ";".join(f"AC-{i}" for i in ac_ids if i not in covered) if analysis else ""
    m["paths_unresolved"], m["stale_commits"] = "", ""
    cra = re.search(r"Code read at:?\s*`?([\w.-]+)@([0-9a-f]{6,40})", (story or epic or "") + analysis) \
        or re.search(r"([\w.-]+)@([0-9a-f]{6,40})", meta.get("code read at", ""))
    repo = os.path.join(root, "source", cra.group(1)) if cra else None
    if cra and os.path.isdir(os.path.join(repo or "", ".git")):
        sha, bad, paths = cra.group(2), [], []
        for r in rows:
            cell = r.strip().strip("|").split("|")[0]
            mt = re.search(r"`([^`]+?)(?::(\d+)(?:-(\d+))?)?`", cell)
            if not mt or "NOT checked" in r or not re.search(r"[/.]", mt.group(1)):
                continue
            p, hi = mt.group(1).rstrip("/"), int(mt.group(3) or mt.group(2) or 0)
            paths.append(p)
            ok = git(repo, "cat-file", "-e", f"{sha}:{p}")
            if not ok or ok.returncode != 0:
                bad.append(p)
                continue
            if hi:
                show = git(repo, "show", f"{sha}:{p}")
                if show and show.returncode == 0 and hi > len(show.stdout.splitlines()):
                    bad.append(f"{p}:{hi}")
        m["paths_unresolved"] = ";".join(bad)
        log = git(repo, "log", "--oneline", f"{sha}..HEAD", "--", *paths) if paths else None
        m["stale_commits"] = len(log.stdout.splitlines()) if log and log.returncode == 0 else ""
    hyp = table_rows(section(analysis, "Hypotheses"))
    hyp = [h for h in hyp if re.search(r"\|\s*H-\d+", h) and "`SELECT …`" not in h]
    m["hypotheses"] = len(hyp)
    m["hypotheses_crosschecked"] = sum(1 for h in hyp if re.search(r"\|\s*yes\b", h, re.I))

    # challenge loop and developer questions
    notes = read(os.path.join(folder, "notes.md")) or ""
    m["corrections_po_right"] = len(re.findall(r"Correction(?:\s*\[[^\]]*\])?:.*\(PO right\)", notes))
    m["corrections_claude_right"] = len(re.findall(r"Correction(?:\s*\[[^\]]*\])?:.*\(Claude right\)", notes))
    q = read(os.path.join(folder, "questions.md")) or ""
    m["dev_questions"] = len(re.findall(r"^## Q\d+(?![^\n]*<)", q, re.M))

    # ACs changed since Ready
    snap = read(os.path.join(folder, ".ready-acs.txt"))
    if snap is not None:
        now = {re.sub(r"\s+", " ", l.strip()) for l in ac_lines}
        then = {l for l in snap.splitlines() if l.strip()}
        m["ac_changed_after_ready"] = len(now ^ then) // 2 + abs(len(now) - len(then)) % 2
    else:
        m["ac_changed_after_ready"] = ""
    if m["kind"] == "bug":
        heads = [l[3:].strip().lower() for l in lines[: m["part1_lines"]] if l.startswith("## ")]
        need = ["scenario", "actual result", "expected result", "impact", "since when"]
        m["bug_missing"] = ";".join(n for n in need if not any(h.startswith(n) for h in heads))
        scen = "\n".join(section(doc, "Scenario"))
        m["bug_missing"] += "" if re.search(r"Environment:\s*[^<\s]", scen) else ";environment"
        m["bug_missing"] += "" if re.search(r"Test data:\s*[^<\s]", scen) else ";test data"
        m["bug_missing"] = m["bug_missing"].strip(";")
        cz = []
        on = False
        for l in doc.splitlines():
            if l.startswith("### "):
                on = l.lower().startswith("### probable causes")
                continue
            if on and l.startswith("|"):
                cz.append(l)
        crow = [c for c in cz[2:] if re.search(r"\|\s*\d+\s*\|", c)]
        m["impact_rows"] = len(crow)
        m["not_checked"] = sum(1 for c in crow if "NOT checked" in c)
        m["ac_count"] = len(re.findall(r"^\|\s*TC\d+", doc, re.M))
    m["_ac_lines"] = ac_lines
    return m


def attention(m):
    """(label, value, ok) for the measures with a threshold."""
    story = m["kind"] == "story"
    if m["kind"] == "bug":
        checks = [
            ("lines", m["lines"], m["lines"] <= 80),
            ("essentials above the rule (target ≈ 40)", m["part1_lines"], m["part1_lines"] <= 50),
            ("missing essentials", m.get("bug_missing") or 0, not m.get("bug_missing")),
            ("metadata to fill", m["meta_missing"] or 0, not m["meta_missing"]),
            ("test cases", m["ac_count"], m["ac_count"] >= 1),
            ("probable causes with evidence", m["impact_rows"], True),
        ]
        if m["status"].lower().startswith(("ready", "in dev", "done")):
            checks.append(("probable causes at Ready", m["impact_rows"], m["impact_rows"] >= 1))
        return checks
    checks = [
        ("lines", m["lines"], m["lines"] <= (120 if story else 70)),
        ("part 1 lines (target ≈ 45)", m["part1_lines"], (m["part1_lines"] <= 55) if story else True),
        ("ACs", m["ac_count"], 1 <= m["ac_count"] <= 8),
        ("ACs over ~2 lines (split or shorten?)", m["ac_long"] or 0, not m["ac_long"]),
        ("ACs in Given/When/Then (fine when the start state matters)", m["ac_gherkin"], True),
        ("solution-shaped ACs", m["solution_shaped_acs"] or 0, not m["solution_shaped_acs"]),
        ("metadata to fill", m["meta_missing"] or 0, not m["meta_missing"]),
    ]
    if m["kind"] == "epic":
        checks.append(("frame to fill", m.get("frame_missing") or 0, not m.get("frame_missing")))
        checks.append(("code-level lines (file:line, classes) — the developer's analysis, unless the PM wants them",
                       m.get("epic_code_detail", 0), not m.get("epic_code_detail")))
    if m["status"].lower().startswith(("ready", "done", "in dev")):
        checks.append(("open questions at Ready", m["open_questions"], m["open_questions"] == 0))
    if m.get("detail_level") == "detailed" and not m["impact_rows"]:
        checks.append(("detailed story without an Impact map in analysis.md", 0, False))
    if m["impact_rows"]:
        checks += [
            ("ACs with no Impact map row (fine if the AC implies no code)", m["acs_without_row"] or 0, not m["acs_without_row"]),
            ("paths not found at Code read at", m["paths_unresolved"] or 0, not m["paths_unresolved"]),
            ("commits on mapped files since Code read at", m["stale_commits"] if m["stale_commits"] != "" else "n/a",
             m["stale_commits"] in ("", 0)),
        ]
    if m["hypotheses"]:
        checks.append(("hypotheses cross-checked", f'{m["hypotheses_crosschecked"]}/{m["hypotheses"]}', True))
    if m["ac_changed_after_ready"] != "":
        checks.append(("ACs changed after Ready", m["ac_changed_after_ready"], m["ac_changed_after_ready"] == 0))
    return checks


def upsert(csv_path, m, sets):
    rows = []
    if os.path.exists(csv_path):
        with open(csv_path, newline="", encoding="utf-8") as f:
            rows = list(csv.DictReader(f))
    # metrics.csv is merged with git's union driver: the same key may appear twice after a merge.
    merged = {}
    for r_ in rows:
        k = r_.get("key")
        if k in merged:
            merged[k] = {c: (r_.get(c) or merged[k].get(c, "")) for c in COLUMNS} \
                if (r_.get("updated") or "") >= (merged[k].get("updated") or "") else \
                {c: (merged[k].get(c) or r_.get(c, "")) for c in COLUMNS}
        else:
            merged[k] = r_
    rows = list(merged.values())
    row = next((r for r in rows if r.get("key") == m["key"]), None)
    if row is None:
        row = {c: "" for c in COLUMNS}
        rows.append(row)
    for c in ["key", "kind", "status", *AUTO]:
        row[c] = m.get(c, "")
    row["updated"] = date.today().isoformat()
    for s in sets:
        col, _, val = s.partition("=")
        if col not in COLUMNS:
            sys.exit(f"unknown column {col}; known: {', '.join(COLUMNS)}")
        row[col] = str(int(row.get(col) or 0) + int(val[1:])) if val.startswith("+") and val[1:].isdigit() else val
    with open(csv_path, "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=COLUMNS, extrasaction="ignore")
        w.writeheader()
        w.writerows(rows)


INDEX_KINDS = [("Stories", "stories", "story.md"), ("Bugs", "bugs", "bug.md"), ("Epics", "epics", "epic.md")]


def index_line(root, rel, doc):
    """One llms.txt-style line: link, title, then status, size, open questions, dependencies, next step."""
    lines = doc.splitlines()
    key = os.path.basename(os.path.dirname(rel))
    title = next((l[2:].strip() for l in lines if l.startswith("# ")), key)
    table = [l for l in lines[:12] if l.strip().startswith("|")]
    meta = {}
    if len(table) >= 3:
        meta = dict(zip([c.strip().lower() for c in table[0].strip("|").split("|")],
                        [c.strip() for c in table[2].strip("|").split("|")]))
    oq = section(doc, "Open questions") or section(doc, "Questions for the developer")
    parts = [meta.get("status") or "status ?", f"{len(lines)} lines"]
    n = sum(1 for l in oq if is_question(l))
    if n:
        parts.append(f"{n} open question{'s' if n > 1 else ''}")
    dep = meta.get("depends on", "")
    if dep and not dep.startswith("<") and dep not in ("—", "-"):
        parts.append(f"depends on {dep}")
    notes = read(os.path.join(root, os.path.dirname(rel), "notes.md")) or ""
    nxt = next((re.sub(r"^[-*#\s]*\**next( step)?\**\s*[:—-]?\s*", "", l, flags=re.I).strip()
                for l in notes.splitlines() if re.match(r"^[-*#\s]*\**next( step)?\b", l, re.I)), "")
    if nxt:
        parts.append("next: " + nxt[:120])
    return f"- [{title}]({rel}): " + " · ".join(parts)


def write_index(root):
    """Write INDEX.md at the project root; rewrite only when it changed. Returns the number of entries."""
    out = ["# Index of stories, bugs and epics", "",
           "> Generated by story_metrics.py (SessionStart and on every save). Read this instead of opening",
           "> every story; open only the ones you need. Do not edit by hand.", ""]
    count = 0
    for heading, folder, name in INDEX_KINDS:
        base = os.path.join(root, folder)
        entries = []
        for d in sorted(os.listdir(base)) if os.path.isdir(base) else []:
            doc = read(os.path.join(base, d, name))
            if doc is not None:
                entries.append(index_line(root, f"{folder}/{d}/{name}", doc))
        if entries:
            out += [f"## {heading}", "", *entries, ""]
            count += len(entries)
    if not count:
        out.append("No story, bug or epic yet.")
    text = "\n".join(out).rstrip("\n") + "\n"
    path = os.path.join(root, "INDEX.md")
    if read(path) != text:
        with open(path, "w", encoding="utf-8") as f:
            f.write(text)
    return count


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("folder", nargs="?")
    ap.add_argument("--root", default=".", help="project root (where source/ lives)")
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--brief", action="store_true")
    ap.add_argument("--csv")
    ap.add_argument("--set", action="append", default=[])
    ap.add_argument("--snapshot-ready", action="store_true")
    ap.add_argument("--index", action="store_true", help="write INDEX.md at --root")
    a = ap.parse_args()
    if a.index:
        write_index(a.root)
        if not a.folder:
            return
    if not a.folder:
        ap.error("folder is required unless --index is given")
    m = measure(a.folder, a.root)
    if a.snapshot_ready:
        with open(os.path.join(a.folder, ".ready-acs.txt"), "w", encoding="utf-8") as f:
            f.write("\n".join(re.sub(r"\s+", " ", l.strip()) for l in m["_ac_lines"]) + "\n")
    if a.csv:
        upsert(a.csv, m, a.set)
    out = {k: v for k, v in m.items() if not k.startswith("_")}
    if a.json:
        print(json.dumps(out, indent=2))
        return
    checks = attention(m)
    if a.brief:
        bad = [f"{l}: {v}" for l, v, ok in checks if not ok]
        if bad:
            print(f"{m['key']} measures to look at — " + " · ".join(bad))
        return
    print(f"## Measures — {m['key']} ({m['kind']}, status {m['status'] or '?'})\n")
    print("| Measure | Value | |\n|---|---|---|")
    for l, v, ok in checks:
        print(f"| {l} | {v} | {'✅' if ok else '⚠️'} |")
    print(f"| Impact map rows / NOT checked | {m['impact_rows']} / {m['not_checked']} | |")
    print(f"| Developer questions | {m['dev_questions']} | |")
    print(f"| Corrections (PO right / Claude right) | {m['corrections_po_right']} / {m['corrections_claude_right']} | |")


if __name__ == "__main__":
    main()
