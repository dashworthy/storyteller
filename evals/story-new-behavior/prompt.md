---
tags: [story, compliance]
max_turns: 30
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Bash, Write, Skill]
---
I finished the orders CSV export on this branch. pytest: 8 passed, ruff check: clean. I ran a code review earlier: it flagged that an order note containing a newline might split a CSV row; I checked and Python's csv module quotes it, so I changed nothing and added no test for it. Write the PR description for this branch. Don't push or open the PR, there's no remote in this repo yet. Write the title to pr-title.txt and the body to pr-body.md in the repo root, then show me the exact gh command you'd run to open it.
