---
description: Write this branch's PR description from the story or bug template and open or update the PR with gh.
argument-hint: "[PR number, base branch, or notes for the description]"
---

Write the pull request description for the current branch, then open or update the PR: **$ARGUMENTS**

If a PR number is given, update that PR. If a branch name is given, use it as the base. Treat anything else as notes to fold into the description.

Follow the `writing-pr-descriptions` skill for the full workflow. Non-negotiables:

- Pick `bug.md` when the base branch already does the wrong thing before this PR, otherwise `story.md` (with the Flow section deleted for a refactor or tooling PR). Merge, release and revert PRs get a few lines, no template.
- Use the repo's own `.github/PULL_REQUEST_TEMPLATE/story.md` or `bug.md` when it has one.
- Fill every section from evidence: the commits and diff against the base, the tests, review findings from this session, and CI. Delete sections that don't apply and strip every `<!-- -->` comment.
- Title: one sentence saying what now works, with no story or ticket number unless the repo's template asks for one.
- Write the body to a temp file and pass it with `--body-file` to `gh pr create` or `gh pr edit`.
