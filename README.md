![storyteller — Turn a branch into a PR description reviewers can follow.](art/banner.svg)

# storyteller

A Claude Code plugin that writes pull request descriptions a reviewer can trust at a glance, then opens or updates the PR with `gh`.

## What it does

- **Picks the template.** `bug.md` when the base branch already does the wrong thing before this PR; `story.md` for new behavior, refactors, tooling, docs and dependency bumps (a refactor or tooling PR drops the Flow section). Merge, release and revert PRs get a few lines, no template.
- **Fills it from evidence**, not memory: `git log` and `git diff <base>...HEAD`, the tests added or changed, review findings from the session, and CI results.
- **Shows rather than tells.** Each point gets the smallest view that makes it: an input and output table, pseudocode, a call tree, a diff, a Mermaid flowchart, before and after screenshots for anything visible. Sections that don't apply are deleted, and every template comment is stripped.
- **Writes a title that says what now works**, with no ticket numbers unless your repo's template asks for one.
- **Opens or updates the PR** through a body file (`gh pr create --body-file` or `gh pr edit --body-file`), since `--template` only works interactively.

## Install (Claude Code)

```
/plugin marketplace add dashworthy/storyteller
/plugin install storyteller@storyteller
```

## Use it

```
/storyteller [PR number, base branch, or notes]
```

Or just ask: "open a PR for this branch", "write the PR description", "update the description on #42". The `writing-pr-descriptions` skill triggers on its own.

Say "draft it, don't open it yet" and it writes the body to a file and shows the `gh` command instead.

## Use your project's own templates

If your repo has `.github/PULL_REQUEST_TEMPLATE/story.md` or `.github/PULL_REQUEST_TEMPLATE/bug.md`, the skill uses it in place of the bundled copy, following your sections and checklist exactly. A repo with only a single `pull_request_template.md` gets that template for every PR.

The bundled templates are a good starting point to copy into a repo: they also work from GitHub's compare page with `?template=story.md` or `?template=bug.md`.

## The templates

**story.md**: new behavior, refactors and tooling.

| Section | Holds |
| --- | --- |
| `Slice: N of M · Depends on: …` | Where the PR sits in a series, and what it needs first |
| Summary | What changes, and why, in a few sentences |
| Screenshots | Before and after, side by side, for anything a user can see |
| Breaking changes | Was / Now / What to change, for every public contract that moves |
| Flow | One diagram per user or data flow introduced or changed |
| Changes | Tables, pseudocode, call trees, file trees or diffs, whichever fits each point |
| Review | Every review finding, how it was verified, and its outcome |
| Checks | The project's real test, lint and size results |

**bug.md**: a fix for behavior the base branch already gets wrong.

| Section | Holds |
| --- | --- |
| `Introduced by: … · Found by: …` | Where the bug came from, and who noticed |
| Summary | What goes wrong, for whom, and what changes |
| Failure cases | Every way it shows up, Before and After |
| Screenshots | Before and after for each visible failure case |
| Trigger | The path from the entry point to the line that breaks |
| Root cause | Why that line is wrong, in a sentence or two |
| Fix | The change, as a diff shaped to the topic |
| Breaking changes | Results some callers relied on that now change |
| Proof | One regression test per failure case, seen failing without the fix |
| Review | Every review finding, how it was verified, and its outcome |
| Checks | The project's real test, lint and size results |

In the Review table, **Verified** is Confirmed, Not reproduced or Suggestion, and **Outcome** is Fixed, Applied, Declined, Follow-up or Not applied.

## Works in Claude Code and Codex

The plugin ships two manifests over one shared `skills/` directory:

- `.claude-plugin/plugin.json`: Claude Code (plus the `/storyteller` command).
- `.codex-plugin/plugin.json`: Codex (loads the same `skills/`).

## Evals

A behavioral eval suite lives in [`evals/`](evals/), run with `claude plugin eval`. Each case scaffolds a small git repo and asks for a PR description without opening it: a story PR, a bug fix, a refactor, a repo with its own templates, and a revert. With the plugin all 26 graders pass; plain Claude passes 69%, mostly missing the flow diagram, the Review table, the bug template's sections and a short revert. See [`evals/README.md`](evals/README.md).

## Structure

```
storyteller/
├── .claude-plugin/plugin.json             # Claude Code manifest
├── .claude-plugin/marketplace.json        # Claude Code marketplace (this repo)
├── .codex-plugin/plugin.json              # Codex manifest (shares skills/)
├── commands/storyteller.md                # /storyteller entry point (Claude Code)
├── skills/writing-pr-descriptions/
│   ├── SKILL.md                           # the workflow (shared)
│   └── templates/                         # story.md and bug.md
└── evals/                                 # claude plugin eval suite (5 cases)
```

## License

MIT
