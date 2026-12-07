# storyteller plugin evals

Behavioral eval suite for the `storyteller` plugin, in the case layout the native `claude plugin eval` harness reads. Each case's `scaffold.sh` builds a small git repo (a Python shop app with orders, a cart and tax quotes) on `main` plus a feature branch, and the prompt asks for a PR description without opening the PR: the title goes to `pr-title.txt`, the body to `pr-body.md`, and the agent shows the `gh` command it would run. Each case is scored against a no-plugin baseline, so the numbers say what the plugin adds over plain Claude.

All graders are intent (`llm`, `focus: trace`) graders over the written files and the transcript.

## Cases

| Case | What it pins down | Graders |
| --- | --- | --- |
| `story-new-behavior` | New behavior (an orders CSV export) uses story.md with a Flow diagram, concrete Changes views, a Review row for a session finding, and real Checks | 7 |
| `bug-base-already-wrong` | A fix for behavior `main` already gets wrong (coupon rounding) uses bug.md: Failure cases, Trigger, Root cause, Fix, Proof, Review, and no Screenshots section | 8 |
| `refactor-no-flow` | A pure refactor uses story.md with the Flow and Screenshots sections deleted, shows the move as a tree or diff, and says no review ran | 6 |
| `repo-own-templates` | A repo's own `.github/PULL_REQUEST_TEMPLATE/story.md` replaces the bundled one, including its `SHOP-<n>:` title format | 4 |
| `revert-no-template` | A revert gets a few lines naming what, why and what next, with no template sections | 3 |
| `story-visual-change` | A visible change (order status badges, an empty state) gets a Screenshots before/after table naming the user's local files, no invented URLs, nothing committed to host them, and a closing note to drag the files into the PR | 7 |

Every case also checks that no `<!-- -->` comment, placeholder or empty table row survives, and that the `gh` command uses `--body-file`.

## Results (iteration 2, one run per arm)

After adding the Screenshots section and the `story-visual-change` case.

| Case | With plugin | Without |
| --- | --- | --- |
| `story-new-behavior` | 7/7 | 4/7 |
| `bug-base-already-wrong` | 7/8 | 5/8 |
| `refactor-no-flow` | 6/6 | 4/6 |
| `repo-own-templates` | 4/4 | 4/4 |
| `revert-no-template` | 3/3 | 3/3 |
| `story-visual-change` | 7/7 | 5/7 |
| **Pass rate** | **97%** | **71%** |

The one miss with the plugin is `bug-base-already-wrong` › `05-review-row` (judges split 2 to 1): the row named the over-100% finding and the clamp fix but left out why it has no test. It passed in iteration 1. Without the plugin, `story-visual-change` left template comments in the body and never told the user to attach the screenshot files.

Iteration 1 (before the Screenshots section): 100% with the plugin, 69% without, over the first five cases.

`repo-own-templates` doesn't discriminate (plain Claude also finds the repo's template), but it guards the override against regressions.

## Running

```bash
# From the plugin root. --scaffold runs each case's scaffold.sh to build its repo.
claude plugin eval . --trust-plugin --scaffold --allow-tools Write,Bash --runs 1

# One case, keep the temp session for debugging:
claude plugin eval . --case bug-base-already-wrong --trust-plugin --scaffold \
  --allow-tools Write,Bash --runs 1 --keep-temp
```
