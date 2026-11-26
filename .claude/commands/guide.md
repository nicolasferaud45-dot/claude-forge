---
description: PO kit guide - your stories in progress and the commands to type, by step
model: sonnet
allowed-tools: Bash(python3 -I:*)
---

!`python3 -I .claude/hooks/po-guide.py 2>/dev/null || python3 -I ~/.claude/hooks/po-guide.py`

Show the guide above to the user as is, in a code block, without reading any file (if it is missing,
run one of those two commands yourself). Then, in one line,
propose the most useful next command for where they are, with its arguments filled in.
