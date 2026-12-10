#!/usr/bin/env python3
"""Grade one eval run: evals/po/grade.py <evals.json> <case name> <workspace> <metrics script>. Prints JSON."""
import csv, glob, json, os, re, subprocess, sys

spec, name, ws, metrics = sys.argv[1:5]
case = next(c for c in json.load(open(spec))["evals"] if c["name"] == name)

def cmp(v, op, want):
    if op == "empty": return v in ("", None, 0, "0")
    try: v, want = float(v), float(want)
    except (TypeError, ValueError):
        if op != "==": return False
    return {"==": v == want, "<=": v <= want, ">=": v >= want}[op]

out = []
for a in case["assertions"]:
    hits = sorted(glob.glob(os.path.join(ws, a.get("glob", "")))) if "glob" in a else []
    ok, ev = False, ""
    if a["kind"] == "exists": ok, ev = bool(hits), ", ".join(os.path.relpath(h, ws) for h in hits) or "none"
    elif a["kind"] == "absent": ok, ev = not hits, ", ".join(os.path.relpath(h, ws) for h in hits) or "none"
    elif a["kind"] == "metric" and hits:
        m = json.loads(subprocess.run([sys.executable, "-I", metrics, hits[0], "--json"], capture_output=True, text=True).stdout or "{}")
        ok, ev = cmp(m.get(a["key"], ""), a["op"], a.get("value")), f'{a["key"]}={m.get(a["key"], "")!r}'
    elif a["kind"] == "grep" and hits:
        ok = bool(re.search(a["regex"], open(hits[0], encoding="utf-8").read())); ev = os.path.relpath(hits[0], ws)
    elif a["kind"] == "csv":
        rows = list(csv.DictReader(open(os.path.join(ws, "metrics.csv")))) if os.path.exists(os.path.join(ws, "metrics.csv")) else []
        row = next((r for r in rows if r["key"] == a["key"]), {})
        ok, ev = cmp(row.get(a["col"], ""), a["op"], a["value"]), f'{a["col"]}={row.get(a["col"], "")!r}'
    else: ev = "no file matched"
    out.append({"text": f'{a["kind"]} {a.get("glob", a.get("key", ""))} {a.get("key", a.get("regex", a.get("col", "")))}'.strip(),
                "passed": ok, "evidence": ev, **({"why": a["why"]} if "why" in a else {})})
print(json.dumps({"case": name, "passed": sum(o["passed"] for o in out), "total": len(out), "expectations": out}, indent=1))
