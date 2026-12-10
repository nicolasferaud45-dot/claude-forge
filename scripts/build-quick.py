#!/usr/bin/env python3
"""Build the NEOS PO kit for AWS Quick desktop, from the Claude Code kit (the single source).

  python3 scripts/build-quick.py [--lang fr|en|es] [--out dist/quick]

Writes <out>/neos-po/ (a Quick plugin folder: plugin.json, mcps.json, tasks.json, README.md and one skill,
skills/neos-po/), <out>/agents/ (the four reviewer custom agents to create by hand) and
<out>/neos-po-quick-<lang>-<version>.zip. Hand-written: quick/SKILL.md and quick/README.md; everything
else is copied from .claude/ and templates/, with command mentions rewritten to the chosen language.
"""
import argparse, json, re, shutil, subprocess, sys, zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / ".claude"
AGENTS = {  # Quick custom agent -> (source file, what it does)
    "NEOS Critic": ("agents/neos-story-critic.md", "Devil's advocate review of a NEOS story, bug or epic before Ready."),
    "NEOS Proposal Check": ("agents/neos-proposal-check.md", "Checks a developer's proposal for an epic against the PM's frame."),
    "NEOS Delivery Check": ("agents/neos-delivery-check.md", "Checks a delivered ticket against its ACs and plans the recette by risk."),
    "NEOS Judge": ("commands/measure-story.md", "Independent judge: scores a NEOS story, bug or epic (1-5) for metrics.csv."),
}
AGENT_PREAMBLE = """You run as an AWS Quick custom agent, in a new chat, independent of the product owner's chat. The user
pastes a brief from the NEOS PO kit: a ticket key and paths in their working folder (and a Read Only code
folder for application code: what the text below calls `source/<repo>/`). Read the files with `file_read`;
run git with `run_python` (`subprocess`) when the method needs it. If you cannot reach a path, name it in one
line and ask the user to attach the `review-bundle.md` their PO chat writes. Never write or change a file.
Your whole answer is pasted back into the PO's chat: return only the output the text below asks for.
"""
JUDGE_NOTE = """In AWS Quick, skip steps 1 and 4 below: the PO's chat runs the measures script and saves your scores.
After your 15 lines, end with exactly one line:
`SCORES testability=<n> comprehension=<n> coverage=<n> consistency=<n> ux=<n|n/a>` (an epic adds `altitude=<n>`).
"""


def split_fm(text):
    """(frontmatter dict of simple keys, body) of a markdown file with optional --- frontmatter."""
    m = re.match(r"^---\n(.*?)\n---\n?", text, re.S)
    if not m:
        return {}, text
    fm = dict(re.findall(r"^([A-Za-z_-]+):[ \t]*(.*)$", m.group(1), re.M))
    return fm, text[m.end():]


def commands(lang):
    """[(id, name, hint, description)] in the chosen language, from .claude/commands and i18n/commands.tsv."""
    rows = {}
    for line in (SRC / "i18n/commands.tsv").read_text(encoding="utf-8").splitlines():
        cols = line.split("\t")
        if not line.startswith("#") and len(cols) == 5 and cols[0] == lang:
            rows[cols[1]] = cols[2:]
    out = []
    for f in sorted((SRC / "commands").glob("*.md")):
        cid = f.stem
        fm, _ = split_fm(f.read_text(encoding="utf-8"))
        if lang == "en":
            name, hint, desc = cid, fm.get("argument-hint", "") or "-", fm.get("description", "")
        elif cid in rows:
            name, hint, desc = rows[cid]
        else:
            sys.exit(f"build-quick: no {lang} name for /{cid} in .claude/i18n/commands.tsv")
        out.append((cid, name, hint, desc))
    return out


def localizer(cmds):
    """Rewrite every '/<id>' command mention to its name, typed without '/', never inside a path or longer name."""
    rules = [(re.compile(r"(?<![\w./-])/" + re.escape(cid) + r"(?![\w-])"), name) for cid, name, _, _ in cmds]
    def localize(text):
        for rx, name in rules:
            text = rx.sub(name, text)
        return text
    return localize


def version():
    tpl = (ROOT / "templates/po-project/CLAUDE.md").read_text(encoding="utf-8")
    v = (re.search(r"forge-po-template: v(\d+)", tpl) or re.search(r"(\d+)", "0")).group(1)
    try:
        sha = subprocess.run(["git", "-C", str(ROOT), "rev-parse", "--short", "HEAD"], capture_output=True,
                             text=True, timeout=10).stdout.strip()
        dirty = subprocess.run(["git", "-C", str(ROOT), "status", "--porcelain"], capture_output=True,
                               text=True, timeout=10).stdout.strip()
    except (OSError, subprocess.TimeoutExpired):
        sha, dirty = "", ""
    return f"1.{v}.0" + (f"+{sha}" if sha else "") + (".dirty" if dirty else "")


def copy_skill(name, dest, localize):
    """Copy a NEOS skill folder; its SKILL.md becomes MODULE.md (Quick must not see it as a second skill)."""
    shutil.copytree(SRC / "skills" / name, dest)
    (dest / "SKILL.md").rename(dest / "MODULE.md")
    for f in dest.rglob("*.md"):
        text = f.read_text(encoding="utf-8")
        if f.name == "MODULE.md":
            text = split_fm(text)[1]
        f.write_text(localize(text), encoding="utf-8")


def yaml_str(s):
    return s.replace("\\", "\\\\").replace('"', '\\"')


def build(lang, out):
    cmds = commands(lang)
    localize = localizer(cmds)
    ver = version()
    plugin = out / "neos-po"
    skill = plugin / "skills" / "neos-po"
    if out.exists():
        shutil.rmtree(out)
    (skill / "modules").mkdir(parents=True)
    (skill / "scripts").mkdir()

    # Plugin manifest (schema of the AWS samples), empty MCP servers and tasks.
    (plugin / "plugin.json").write_text(json.dumps({
        "$schema": "https://agent-plugins.org/schemas/1.0.0/plugin.schema.json",
        "name": "neos-po", "id": "neos-po", "version": ver.split("+")[0], "format_version": "0.1",
        "description": "NEOS product-owner kit: stories, bugs and epics with independent reviews, built from the Claude Code kit.",
        "keywords": ["neos", "product owner", "user story", "epic", "bug"]}, indent=2) + "\n", encoding="utf-8")
    for f in ("mcps.json", "tasks.json"):
        (plugin / f).write_text("[]\n", encoding="utf-8")
    shutil.copy2(ROOT / "quick/README.md", plugin / "README.md")

    # The two NEOS skills, as folders of the one Quick skill.
    copy_skill("neos-story", skill / "neos-story", localize)
    copy_skill("neos-epic", skill / "neos-epic", localize)
    shutil.rmtree(skill / "neos-story/scripts")   # one copy, in scripts/ below

    # Workspace rules: the PO project's CLAUDE.md.
    ws = (ROOT / "templates/po-project/CLAUDE.md").read_text(encoding="utf-8")
    ws = re.sub(r"^<!-- forge-po-template: v\d+ -->\n", "", ws, flags=re.M)
    (skill / "modules/workspace.md").write_text(localize(ws), encoding="utf-8")

    # One module per command.
    table = ["| Type | Module | What it does |", "|---|---|---|"]
    for cid, name, hint, desc in cmds:
        _, body = split_fm((SRC / "commands" / f"{cid}.md").read_text(encoding="utf-8"))
        if cid == "guide":
            body = re.sub(r"^!`.*`\n", "Run `po-guide.py --quick .neos-po` with `run_python` (SKILL.md → *Python*); its output is the guide.\n", body, flags=re.M)
            body = body.replace(" (if it is missing, run one of those two commands yourself)", "")
        body = body.replace("$ARGUMENTS", "**ARGS**")
        args = "" if hint == "-" else f"Arguments: `{hint}`\n\n"
        (skill / "modules" / f"{name}.md").write_text(localize(f"# {name} — {desc}\n\n{args}{body.lstrip()}"), encoding="utf-8")
        table.append(f"| `{name}{'' if hint == '-' else ' ' + hint}` | `modules/{name}.md` | {desc} |")

    # Scripts, run from .neos-po/ in the working folder (SKILL.md → Start of every chat).
    for src in (SRC / "skills/neos-story/scripts/story_metrics.py", SRC / "skills/forge/change_risk.py", SRC / "hooks/po-guide.py"):
        shutil.copy2(src, skill / "scripts" / src.name)
    (skill / "scripts/commands.tsv").write_text("".join(f"{c}\t{n}\t{h}\t{d}\n" for c, n, h, d in cmds), encoding="utf-8")
    (skill / "scripts/lang").write_text(lang + "\n", encoding="utf-8")

    # Entry skill.
    names = [n for _, n, _, _ in cmds]
    by_id = {c: n for c, n, _, _ in cmds}
    desc = ("NEOS product-owner kit: write, review and follow NEOS user stories, bugs and epics in the working folder "
            "(story, light technical story, bug ticket, PM epic framing, devil's advocate review, developer questions, "
            "delivery check with a recette plan, measures). Use when the user types one of its commands ("
            + ", ".join(names) + ") or asks to write, refine, review or resume a NEOS story, bug or epic. "
            "Application code is read only. Built from the Claude Code PO kit " + ver + ".")
    patterns = [f"  - pattern: '(?i)^\\s*/?(?:{'|'.join(names)})(?![\\w-])'", "    confidence: 0.95",
                "  - pattern: '(?i)\\b(?:user story|NEOS (?:story|epic|bug)|(?:story|epic|bug) NEOS)\\b'", "    confidence: 0.70"]
    entry = (ROOT / "quick/SKILL.md").read_text(encoding="utf-8")
    for k, v in {"DESCRIPTION": yaml_str(desc), "TRIGGER": "neos po story epic bug " + " ".join(names),
                 "PATTERNS": "\n".join(patterns), "VERSION": ver, "COMMANDS_TABLE": "\n".join(table),
                 "EXAMPLE": f"{by_id['new-story']} NEOSAM-1234"}.items():
        entry = entry.replace("{{" + k + "}}", v)
    (skill / "SKILL.md").write_text(localize(entry), encoding="utf-8")

    # The four reviewer custom agents, created by hand in Quick (outside the plugin folder).
    (out / "agents").mkdir()
    for title, (src, what) in AGENTS.items():
        fm, body = split_fm((SRC / src).read_text(encoding="utf-8"))
        body = body.replace("$ARGUMENTS", "the ticket key in the brief")
        if title == "NEOS Judge":
            body = JUDGE_NOTE + "\n" + body
        instructions = localize(AGENT_PREAMBLE + "\n" + body.strip() + "\n")
        (out / "agents" / (title.replace(" ", "-") + ".md")).write_text(
            f"# {title}\n\n- **Name:** {title}\n- **Description:** {what}\n- **Response mode:** Smart\n"
            f"- **Knowledge:** the stories working folder (Full) and the code folder (Read Only)\n\n"
            f"## Instructions — paste everything below this line\n\n{instructions}", encoding="utf-8")

    # Zip of the plugin folder, the folder at the top.
    archive = out / f"neos-po-quick-{lang}-{ver.replace('+', '-')}.zip"
    with zipfile.ZipFile(archive, "w", zipfile.ZIP_DEFLATED) as z:
        for f in sorted(plugin.rglob("*")):
            if f.is_file():
                z.write(f, Path("neos-po") / f.relative_to(plugin))
    return plugin, archive


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--lang", default="fr", choices=["fr", "en", "es"])
    ap.add_argument("--out", default=str(ROOT / "dist/quick"))
    a = ap.parse_args()
    plugin, archive = build(a.lang, Path(a.out))
    print(f"quick: {plugin}\nquick: {archive}\nquick: agents to create by hand -> {Path(a.out) / 'agents'}")


if __name__ == "__main__":
    main()
