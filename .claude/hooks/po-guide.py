"""PO kit guide: the user's work in progress and the commands to type, in the installed language.

  po-guide.py           full guide (printed by the /guide command)
  po-guide.py --quick <kit dir> [--short]   AWS Quick build: commands.tsv and lang in <kit dir>, names typed
                        without "/", "new chat" instead of /clear; --short for the start-of-chat guide
  po-guide.py --hook    SessionStart hook (via story-metrics.sh): on startup, /clear and resume, show a short
                        guide to the user (systemMessage) and tell Claude which command names to use.
Reads <root>/INDEX.md and the forge dir's lang + commands.tsv written by install.sh. Never fails loudly.
"""
import json, os, re, sys

STAGES = [("start", ["new-story", "new-bug", "new-epic"]),
          ("resume", ["resume-story", "guide"]),
          ("write", ["story-review", "dev-question", "measure-story", "end-story"]),
          ("proposal", ["check-proposal"]),
          ("delivered", ["check-delivery", "story-outcome"]),
          ("monthly", ["metrics-review"])]

TEXT = {
    "en": {"title": "PO kit — where to pick up", "parked": "Set aside (to start separately):", "progress": "In progress:", "none": "Nothing in progress.",
           "more": "{n} more: {cmd}", "all": "All commands: {cmd}", "start": "Start something new", "sep": ": ", "tech": "technical",
           "resume": "Pick up and find your way", "write": "While writing", "delivered": "After the developer delivers",
           "proposal": "When the developer proposes a plan for an epic", "monthly": "Once a month", "tip": "Tip: one session per story — /clear, then the resume command above."},
    "fr": {"title": "Kit PO — par où reprendre", "parked": "Laissé de côté (à lancer séparément) :", "progress": "En cours :", "none": "Rien en cours.",
           "more": "{n} de plus : {cmd}", "all": "Toutes les commandes : {cmd}", "start": "Commencer quelque chose", "sep": " : ", "tech": "technique",
           "resume": "Reprendre et s'y retrouver", "write": "Pendant l'écriture", "delivered": "Après la livraison du développeur",
           "proposal": "Quand le développeur propose son plan pour un epic", "monthly": "Une fois par mois", "tip": "Astuce : une session par story — /clear, puis la commande de reprise ci-dessus."},
    "es": {"title": "Kit PO — por dónde retomar", "parked": "Dejado de lado (para empezar aparte):", "progress": "En curso:", "none": "Nada en curso.",
           "more": "{n} más: {cmd}", "all": "Todos los comandos: {cmd}", "start": "Empezar algo nuevo", "sep": ": ", "tech": "técnica",
           "resume": "Retomar y orientarse", "write": "Mientras escribes", "delivered": "Después de la entrega del desarrollador",
           "proposal": "Cuando el desarrollador propone su plan para una épica", "monthly": "Una vez al mes", "tip": "Consejo: una sesión por historia — /clear y luego el comando para retomar."},
}


def read(path):
    try:
        with open(path, encoding="utf-8") as f:
            return f.read()
    except OSError:
        return None


PREFIX = "/"      # Claude Code commands; AWS Quick names are typed without it
KIT = None        # --quick <kit dir>


def forge_dir(root):
    if KIT:
        return KIT if os.path.isfile(os.path.join(KIT, "commands.tsv")) else None
    for d in (os.path.join(root, ".claude", "forge"), os.path.expanduser("~/.claude/forge")):
        if os.path.isfile(os.path.join(d, "commands.tsv")):
            return d
    return None


def load(root):
    d = forge_dir(root)
    if not d:
        return None, {}
    lang = (read(os.path.join(d, "lang")) or "en").strip()
    cmds = {}
    for line in (read(os.path.join(d, "commands.tsv")) or "").splitlines():
        cols = line.split("\t")
        if len(cols) == 4 and not line.startswith("#"):
            cmds[cols[0]] = {"name": cols[1], "hint": "" if cols[2] == "-" else cols[2], "desc": cols[3]}
    return (lang if lang in TEXT else "en"), cmds


def in_progress(root):
    """(key, title, status, next) for every story, bug and epic in INDEX.md that is not Done; Ready last."""
    items = []
    for line in (read(os.path.join(root, "INDEX.md")) or "").splitlines():
        m = re.match(r"^- \[(.*)\]\((?:stories|bugs|epics)/([^/]+)/[a-z]+\.md\): (.*)$", line)
        if not m:
            continue
        title, folder, rest = m.groups()
        parts = rest.split(" · ")
        status = parts[0].strip()
        if status.lower().startswith("done"):
            continue
        key = (re.match(r"^([A-Za-z][A-Za-z0-9]*-\d+)", folder) or re.match(r"(.*)", folder)).group(1)
        nxt = next((p[6:] for p in parts if p.startswith("next: ")), "")
        items.append((key, title, status, nxt))
    return sorted(items, key=lambda i: i[2].lower().startswith("ready"))


KIND_CMD = {"story": "new-story", "tech-story": "new-story", "bug": "new-bug", "epic": "new-epic"}


def parked(root):
    """(title, kind, from_key) for every unchecked item under '## Future consideration' in a notes.md."""
    out = []
    for folder in ("stories", "bugs", "epics"):
        base = os.path.join(root, folder)
        for d in sorted(os.listdir(base)) if os.path.isdir(base) else []:
            inside = False
            for line in (read(os.path.join(base, d, "notes.md")) or "").splitlines():
                if line.startswith("#"):
                    inside = line.lstrip("# ").lower().startswith("future consideration")
                    continue
                m = re.match(r"^\s*[-*] \[ \] (.+?)\s*\((story|tech-story|bug|epic)\)", line) if inside else None
                if m:
                    key = (re.match(r"^([A-Za-z][A-Za-z0-9]*-\d+)", d) or re.match(r"(.*)", d)).group(1)
                    out.append((m.group(1).strip(), m.group(2), key))
    return out


def parked_lines(items, cmds, limit, t):
    if not items:
        return []
    out = [t["parked"]]
    for title, kind, key in items[:limit]:
        arg = chr(34) + clip(title, 50) + chr(34) + (" " + t["tech"] if kind == "tech-story" else "")
        out.append(f'  {cmd(cmds, KIND_CMD[kind], arg)}   ({key})')
    if len(items) > limit:
        out.append("  " + t["more"].format(n=len(items) - limit, cmd=cmd(cmds, "guide", "")))
    return out


def cmd(cmds, cid, arg=None):
    """/name, then arg if given, else the argument hint; arg="" means the bare name."""
    c = cmds.get(cid, {"name": cid, "hint": ""})
    tail = arg if arg is not None else c["hint"]
    return PREFIX + c["name"] + (" " + tail if tail else "")


def clip(text, n):
    return text if len(text) <= n else text[:n - 1].rsplit(" ", 1)[0] + "…"


def progress_lines(items, cmds, limit, t):
    if not items:
        return [t["none"]]
    out = [t["progress"]]
    for key, title, status, nxt in items[:limit]:
        title = re.sub(r"^[A-Za-z][A-Za-z0-9]*-[\dX]+\s*[—:-]\s*", "", title)   # the key is already shown
        extra = status + (" · " + clip(nxt, 60) if nxt else "")
        out.append(f"  {cmd(cmds, 'resume-story', key)} — {clip(title, 50)} ({extra})")
    if len(items) > limit:
        out.append("  " + t["more"].format(n=len(items) - limit, cmd=cmd(cmds, "guide", "")))
    return out


def short_guide(root, lang, cmds):
    t = TEXT[lang]
    starts = " · ".join(cmd(cmds, c, "") for c in STAGES[0][1])
    return "\n".join([t["title"], *progress_lines(in_progress(root), cmds, 3, t), *parked_lines(parked(root), cmds, 3, t),
                      t["start"] + t["sep"] + starts,
                      t["all"].format(cmd=cmd(cmds, "guide", ""))])


def full_guide(root, lang, cmds):
    t = TEXT[lang]
    out = [t["title"], "", *progress_lines(in_progress(root), cmds, 10, t)]
    if parked(root):
        out += ["", *parked_lines(parked(root), cmds, 10, t)]
    for stage, ids in STAGES:
        out += ["", t[stage]]
        out += [f"  {cmd(cmds, c)} — {cmds[c]['desc']}" for c in ids if c in cmds]
    return "\n".join(out + ["", t["tip"]])


QUICK_TIP = {"en": "Tip: one chat per story — open a new chat, then type the resume command above.",
             "fr": "Astuce : une conversation par story — ouvre une nouvelle conversation, puis tape la commande de reprise ci-dessus.",
             "es": "Consejo: una conversación por historia — abre una conversación nueva y escribe el comando para retomar."}


def main():
    global PREFIX, KIT
    root = os.environ.get("CLAUDE_PROJECT_DIR") or os.getcwd()
    if "--quick" in sys.argv:
        i = sys.argv.index("--quick")
        KIT, PREFIX = (sys.argv[i + 1] if i + 1 < len(sys.argv) else "."), ""
        for lang_ in TEXT:
            TEXT[lang_]["tip"] = QUICK_TIP[lang_]
    lang, cmds = load(root)
    if "--short" in sys.argv:
        print(short_guide(root, lang or "en", cmds) if cmds else "PO kit not found.")
        return
    if "--hook" not in sys.argv:
        print(full_guide(root, lang or "en", cmds) if cmds else "PO kit not installed here (./install.sh --po).")
        return
    try:
        source = json.load(sys.stdin).get("source", "")
    except Exception:
        source = ""
    if not cmds or source not in ("startup", "clear", "resume"):
        return
    if not any(os.path.isdir(os.path.join(root, d)) for d in ("stories", "bugs", "epics")):
        return
    names = ", ".join("/" + cmds[c]["name"] for _, ids in STAGES for c in ids if c in cmds)
    work = "; ".join(f"{k} {s}" + (f" (next: {clip(n, 60)})" if n else "") for k, _, s, n in in_progress(root)[:10])
    later = "; ".join(f"{clip(ti, 50)} ({ki}, from {k})" for ti, ki, k in parked(root)[:10])
    context = (f"The user was just shown the PO kit guide (session {source}); do not repeat it unless asked. "
               f"Not Done: {work or 'none'}. Set aside for later: {later or 'none'}. Use these instead of reading INDEX.md; "
               "read it only for a Done item. "
               f"The kit's commands are installed in '{lang}' and only these exist: {names}. Whenever you propose "
               "an action one of them covers, give the exact command to type with its arguments filled in.")
    print(json.dumps({"systemMessage": short_guide(root, lang, cmds),
                      "hookSpecificOutput": {"hookEventName": "SessionStart", "additionalContext": context}},
                     ensure_ascii=False))


if __name__ == "__main__":
    try:
        main()
    except Exception:
        pass
