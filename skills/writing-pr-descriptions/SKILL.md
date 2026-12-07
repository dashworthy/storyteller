---
name: writing-pr-descriptions
description: Write a pull request description from a story or bug template, filled from the branch's commits, diff, tests, review findings and CI results, then open or update the PR with gh. Use whenever the user asks to open a PR, create a pull request, write, draft or update a PR description or PR body, fill the PR template, or describe a branch for review, even if they don't mention templates. Also use for revert, merge and release PRs.
---

# Writing PR descriptions

A reviewer should be able to read the description and know what changed, why, and why they can trust it, without opening the diff first. Every claim in it comes from evidence on the branch or in this session, never from memory or guesswork.

The bundled templates are `templates/story.md` and `templates/bug.md`, next to this file.

## 1. Gather the evidence

Work out the base branch first: the existing PR's base (`gh pr view --json number,url,baseRefName`), else the repo's default branch (`gh repo view --json defaultBranchRef -q .defaultBranchRef.name`), else `main`. If `origin/<base>` exists and is newer than the local branch, compare against it.

Then collect:

- `git log --oneline <base>..HEAD` and `git diff --stat <base>...HEAD`, then the full `git diff <base>...HEAD` for the files that matter. The three-dot diff shows only what this branch did, not what landed on the base since.
- The tests added or changed on the branch, by file and test name. They are the proof for a bug and the behavior table for a story.
- Review findings from this session (a code review, a security review, a reviewer's comments), including the ones that were not applied.
- Before and after screenshots, when the PR changes anything a user can see (a page, a component, an email, a PDF, a CLI's output). Use the ones the user gave or that were taken in this session; otherwise run the app on the base branch and on this branch and capture the same screen at the same size with the same data. Include the states the change touches (empty, error, a narrow screen), and for a bug, each visible failure case.
- CI and local check results: `gh pr checks <n>` when a PR exists, plus any test, lint or static-analysis runs in this session. Report only results you saw. A check that hasn't run stays unchecked with "not run".

## 2. Pick the template

Ask one question: **did the base branch already do the wrong thing before this PR?**

| The PR | Template |
| --- | --- |
| Fixes behavior that is wrong on the base branch | `bug.md` |
| Adds or changes behavior | `story.md` |
| Refactors, tooling, CI, config, docs, dependency bumps | `story.md` with the Flow section deleted |
| Merges one branch into another, cuts a release, or reverts a PR | No template: a few lines (see below) |

When a PR does both, use the template for its main purpose and mention the smaller part under Changes (or Fix). A bug found and fixed inside a story that never shipped is part of the story, not a bug: the base branch never had it.

**Merge, release and revert PRs** get a short body instead: what it merges, releases or reverts, why, and links to the PRs it carries or undoes. For a revert, name the reverted PR or commit, what broke, and what happens next (a fix PR, a re-land). Three to six lines is right.

## 3. Use the project's templates when it has them

If the repo has `.github/PULL_REQUEST_TEMPLATE/story.md` or `.github/PULL_REQUEST_TEMPLATE/bug.md`, use that file in place of the bundled copy of the same name. The project's version is what its reviewers expect, so follow its sections, header and checklist exactly, even where they differ from the bundled ones. If the repo has only a single `.github/pull_request_template.md` (any casing, also at the root or in `docs/`), use that for every PR.

## 4. Fill it

Copy the template, then go section by section:

- **Follow each section's `<!-- -->` guidance**, then delete the comment. The finished body has no `<!--` left in it.
- **Pick the smallest view that makes each point**: an input and output table for behavior, a request and response for an API, pseudocode for logic, a call tree for control flow, a shallow file tree for a broad refactor, a diff shaped to the topic for a change to an existing shape, a Mermaid flowchart for a user or data flow. Place each view next to the one or two sentences it supports. One good table beats three paragraphs.
- **Use real names from the diff**: file paths, function names, test names, commit hashes. Never leave the template's example content (checkout, CSV export, coupons) unless that is what the PR actually changed.
- **Delete sections that don't apply**, heading and all: Breaking changes when nothing breaks, Flow for a refactor or tooling PR, Screenshots when nothing visible changes, a header field with nothing to say. An empty section with "N/A" costs the reader more than a missing one.
- **Header line**: in story.md, keep `**Slice:** N of M` only when the PR is one of a planned series, and `**Depends on:**` only when it needs another PR or branch first; delete the line when neither applies. In bug.md, fill `**Introduced by:**` from `git log -S` or `git blame` on the broken line when you can find it, else "unknown", and `**Found by:**` from what the session shows.
- **Screenshots**: `gh` can't upload images. Embed image URLs the user gave you. For screenshots you have only as files, put each file's name in its cell and tell the user, in your final message, to drag those files into the PR's Screenshots section on GitHub. Don't commit screenshots to the branch just to host them. When a visible change has no screenshots and you couldn't take them, keep the section with one line naming the screens that need them, and say so in your final message.
- **Review table**: one row per finding, in the order the reviews ran, with Verified as **Confirmed** (name the test that failed first), **Not reproduced**, or **Suggestion**, and Outcome as **Fixed** (commit), **Applied**, **Declined** (with the reason), **Follow-up**, or **Not applied**. If no review ran, replace the table with one line saying so.
- **Checks**: replace the placeholders with the project's real commands (from its CI config, `package.json`, `composer.json`, `Makefile`, `pyproject.toml` and so on) and the results you saw. Tick only what passed.

Before moving on, scan the body: no `<!--`, no `<placeholder>`, no empty table rows like `| 1 | | |`, no example content left over.

## 5. Title

One sentence saying what now works, in the user's or reviewer's terms: "Customers can export their orders as CSV", "Percentage coupons round to the nearest cent". Not the branch name, not a list of files, not "Fix bug".

Leave story, ticket and issue numbers out of the title unless the repo's own template asks for one. They belong in the body, if anywhere.

## 6. Open or update the PR

`gh pr create --template` only works in an interactive editor, so always go through a file:

```bash
body=$(mktemp -t pr-body.XXXXXX.md)
# write the finished body to "$body"
gh pr view --json number,url 2>/dev/null           # is there a PR for this branch already?
git push -u origin HEAD                              # if the branch has no upstream yet
gh pr create --base <base> --title "<sentence saying what now works>" --body-file "$body"
# or, when a PR exists:
gh pr edit <n> --body-file "$body"                  # add --title "..." only if the title is wrong
```

If the user asked only for the description ("write", "draft", "don't open it yet"), write the body to a file, show the `gh` command, and stop there. Opening a PR is visible to the whole team, so do it only when they asked for the PR itself.

Finish by giving the PR URL (or the body file's path) and naming the template you used and why, in one line. If screenshots still need attaching, list their file paths after it.
