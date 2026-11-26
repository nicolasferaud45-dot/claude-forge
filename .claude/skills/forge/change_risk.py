#!/usr/bin/env python3
"""Deterministic change risk of a delivered branch, per changed file — no LLM, no build, read-only.

Usage:
  change_risk.py --repo <git repo> --base <ref> [--head <ref>] [--json]
  change_risk.py --base <tree-0> --head <tree-n> --two-dot --history HEAD    (forge: uncommitted snapshots)

Risk = likelihood signals read from git and the code (size, fan-in, past fixes, churn, sensitive kind,
tests touched, changed-line coverage when a JaCoCo report already exists), scored into low / medium / high
with the reasons spelled out. Thresholds are starting defaults: calibrate them against recette outcomes.
The diff is `base...head` (changes on head since the merge base), as a merge request shows it; with
--two-dot it is `base head`, which also accepts git tree ids. History (fixes, churn) is read at --history.
"""
import argparse, glob, json, os, re, subprocess, sys
import xml.etree.ElementTree as ET
from datetime import datetime, timezone

TEST_RE = re.compile(r"(^|/)(test|tests|__tests__|spec|it)/|(Test|Tests|IT)\.(java|kt)$|\.(spec|test)\.[jt]sx?$|(^|/)test_[^/]*\.py$")
KINDS = [  # (kind, path regex, points)
    ("migration", re.compile(r"\.sql$|(^|/)(db|migration|migrations|liquibase|flyway|changelog)/", re.I), 2),
    ("security", re.compile(r"auth|security|crypto|password|token|permission|role", re.I), 2),
    ("interface", re.compile(r"api|rest|controller|dto|xsd|wsdl|export|import|mapper|serializ|payload|feed", re.I), 1),
    ("config", re.compile(r"\.(properties|ya?ml|conf|ini)$|(^|/)(pom\.xml|build\.gradle(\.kts)?|package\.json)$", re.I), 1),
]
CODE_RE = re.compile(r"\.(java|kt|scala|groovy|ts|tsx|js|jsx|vue|py|go|cs|rb|php|sql|html|scss|css)$")


def exists_at(repo, ref, path):
    return subprocess.run(["git", "-C", repo, "cat-file", "-e", f"{ref}:{path}"], capture_output=True).returncode == 0


def git(repo, *args):
    r = subprocess.run(["git", "-C", repo, *args], capture_output=True, text=True)
    return r.stdout if r.returncode == 0 else ""


RANGE = []  # diff arguments: [f"{base}...{head}"] or [base, head] with --two-dot


def changed_files(repo):
    out = []
    for line in git(repo, "diff", "--numstat", "-M", *RANGE).splitlines():
        a, d, path = line.split("\t", 2)
        if " => " in path:  # rename: keep the new path
            path = re.sub(r"\{[^{}]* => ([^{}]*)\}", r"\1", path).split(" => ")[-1].replace("//", "/")
        out.append({"file": path, "added": int(a) if a.isdigit() else 0, "removed": int(d) if d.isdigit() else 0})
    return out


def added_lines(repo, path):
    """Line numbers added or changed on head, from a zero-context diff."""
    lines = set()
    for m in re.finditer(r"^@@ -\S+ \+(\d+)(?:,(\d+))? @@", git(repo, "diff", "-U0", *RANGE, "--", path), re.M):
        start, count = int(m.group(1)), int(m.group(2) or 1)
        lines.update(range(start, start + count))
    return lines


def jacoco(repo):
    """{'pkg/Name.java': {line: covered}} from existing JaCoCo XML reports, and the report paths."""
    reports = [p for p in glob.glob(os.path.join(repo, "**", "jacoco*.xml"), recursive=True)
               if "node_modules" not in p][:20]
    cov = {}
    for rp in reports:
        try:
            root = ET.parse(rp).getroot()
        except ET.ParseError:
            continue
        for pkg in root.iter("package"):
            for sf in pkg.iter("sourcefile"):
                key = f"{pkg.get('name')}/{sf.get('name')}"
                lines = cov.setdefault(key, {})
                for ln in sf.iter("line"):
                    nr, ci, mi = int(ln.get("nr")), int(ln.get("ci", 0)), int(ln.get("mi", 0))
                    if ci or mi:
                        lines[nr] = lines.get(nr, False) or ci > 0
    return cov, reports


def assess(repo, base, head, f, changed, cov):
    """base is the history ref (a commit); head the new state (commit or tree id)."""
    path, reasons, score = f["file"], [], 0
    f["test"] = bool(TEST_RE.search(path))
    f["kinds"] = [k for k, rx, _ in KINDS if rx.search(path)]
    if f["test"] or not exists_at(repo, head, path):
        f.update(level="test" if f["test"] else "deleted", score=0, reasons=[])
        return f
    size = f["added"] + f["removed"]
    if size > 200: score += 2; reasons.append(f"{size} lines changed")
    elif size > 50: score += 1; reasons.append(f"{size} lines changed")
    stem = os.path.splitext(os.path.basename(path))[0]
    f["fan_in"] = 0
    if CODE_RE.search(path) and len(stem) >= 4 and stem.lower() not in ("index", "main", "utils", "types", "config"):
        users = [u for u in git(repo, "grep", "-l", "-w", "-F", stem, head, "--").splitlines()
                 if u.split(":", 1)[-1] != path]
        f["fan_in"] = len(users)
        if f["fan_in"] >= 20: score += 2; reasons.append(f"used by {f['fan_in']} files")
        elif f["fan_in"] >= 5: score += 1; reasons.append(f"used by {f['fan_in']} files")
    f["fixes_24m"] = len(git(repo, "log", "--since=24.months", "-i", "-E", "--grep=fix|bug|hotfix|regression|correctif",
                             "--format=%h", base, "--", path).split())
    if f["fixes_24m"] >= 3: score += 2; reasons.append(f"fixed {f['fixes_24m']} times in 24 months")
    elif f["fixes_24m"] >= 1: score += 1; reasons.append(f"fixed {f['fixes_24m']} time(s) in 24 months")
    f["churn_12m"] = len(git(repo, "log", "--since=12.months", "--format=%h", base, "--", path).split())
    if f["churn_12m"] >= 10: score += 1; reasons.append(f"changed {f['churn_12m']} times in 12 months")
    for k, _, pts in KINDS:
        if k in f["kinds"]: score += pts; reasons.append(k)
    f["test_touched"] = any(c["test"] and stem.lower() in os.path.basename(c["file"]).lower() for c in changed)
    if CODE_RE.search(path) and not f["test_touched"]:
        score += 1; reasons.append("no matching test changed")
    f["changed_line_coverage"] = None
    key = next((k for k in cov if path.endswith(k) or path.endswith(k.split("/")[-1]) and k.split("/")[-1] == os.path.basename(path)), None)
    if key:
        mine = [n for n in added_lines(repo, path) if n in cov[key]]
        if mine:
            pct = round(100 * sum(cov[key][n] for n in mine) / len(mine))
            f["changed_line_coverage"] = pct
            if pct < 50: score += 2; reasons.append(f"{pct}% of changed lines covered")
            elif pct < 80: score += 1; reasons.append(f"{pct}% of changed lines covered")
            else: reasons.append(f"{pct}% of changed lines covered")
    f["score"], f["reasons"] = score, reasons
    f["level"] = "high" if score >= 5 else "medium" if score >= 3 else "low"
    return f


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--repo", default=".")
    ap.add_argument("--base", required=True, help="target branch or commit (e.g. origin/develop)")
    ap.add_argument("--head", default="HEAD")
    ap.add_argument("--two-dot", action="store_true", help="diff base head directly (accepts tree ids)")
    ap.add_argument("--history", help="commit to read fixes and churn at (default: base)")
    ap.add_argument("--json", action="store_true")
    a = ap.parse_args()
    kind = "" if a.two_dot else "^{commit}"
    hist = a.history or a.base
    for ref in (a.base, a.head):
        if not git(a.repo, "rev-parse", "--verify", f"{ref}{kind}"):
            sys.exit(f"unknown ref: {ref} in {a.repo}")
    if not git(a.repo, "rev-parse", "--verify", f"{hist}^{{commit}}"):
        sys.exit(f"--history must be a commit: {hist}")
    RANGE[:] = [a.base, a.head] if a.two_dot else [f"{a.base}...{a.head}"]
    changed = changed_files(a.repo)
    for c in changed:
        c["test"] = bool(TEST_RE.search(c["file"]))
    cov, reports = jacoco(a.repo)
    rows = [assess(a.repo, hist, a.head, c, changed, cov) for c in changed]
    head_time = git(a.repo, "log", "-1", "--format=%ct", a.head).strip() if not a.two_dot else ""
    stale = [r for r in reports if head_time and os.path.getmtime(r) < int(head_time)]
    levels = [r["level"] for r in rows]
    overall = "high" if "high" in levels else "medium" if "medium" in levels else "low"
    summary = {
        "repo": os.path.basename(os.path.abspath(a.repo)), "base": a.base, "head": a.head,
        "head_sha": git(a.repo, "rev-parse", "--short", a.head).strip(), "range": " ".join(re.sub(r"\b([0-9a-f]{12})[0-9a-f]{28}\b", r"\1", x) for x in RANGE),
        "files": len(rows), "added": sum(r["added"] for r in rows), "removed": sum(r["removed"] for r in rows),
        "tests_changed": sum(r["level"] == "test" for r in rows), "overall": overall,
        "counts": {l: levels.count(l) for l in ("high", "medium", "low")},
        "coverage": ("absent: no JaCoCo report in the repository" if not reports else
                     f"JaCoCo: {len(reports)} report(s)" + (f", {len(stale)} older than head (may be stale)" if stale else "")),
    }
    if a.json:
        print(json.dumps({"summary": summary, "files": rows}, indent=2))
        return
    s = summary
    print(f"change risk: {s['repo']} {s['range']} ({s['head_sha']}) — {s['files']} files, "
          f"+{s['added']} −{s['removed']}, {s['tests_changed']} test files — overall **{overall.upper()}** "
          f"({s['counts']['high']} high, {s['counts']['medium']} medium, {s['counts']['low']} low)")
    print(f"coverage: {s['coverage']}\n")
    print("| Risk | File | Changed | Why |\n|------|------|---------|-----|")
    order = {"high": 0, "medium": 1, "low": 2, "deleted": 3, "test": 4}
    shown = sorted((r for r in rows if r["level"] != "test"), key=lambda r: (order[r["level"]], -r["score"]))
    for r in shown[:30]:
        print(f"| {r['level']} | {r['file']} | +{r['added']} −{r['removed']} | {', '.join(r['reasons']) or '—'} |")
    if len(shown) > 30:
        print(f"| … | {len(shown) - 30} more files, all {shown[30]['level']} or lower | | |")
    print("\nThresholds are defaults (score ≥ 5 high, ≥ 3 medium); calibrate against recette bugs.")


if __name__ == "__main__":
    main()
