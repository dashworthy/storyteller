# writing-pr-descriptions plugin evals

Behavioral eval suite for the `writing-pr-descriptions` plugin, in the case layout the native `claude plugin eval` harness reads. Each case's `scaffold.sh` builds a small git repo (a Python shop app with orders, a cart and tax quotes) on `main` plus a feature branch, and the prompt asks for a PR description without opening the PR: the title goes to `pr-title.txt`, the body to `pr-body.md`, and the agent shows the `gh` command it would run. Each case is scored against a no-plugin baseline, so the numbers say what the plugin adds over plain Claude.

All graders are intent (`llm`, `focus: trace`) graders over the written files and the transcript.

## Cases

| Case | What it pins down | Graders |
| --- | --- | --- |
| `story-new-behavior` | New behavior (an orders CSV export) uses story.md with a Flow diagram, concrete Changes views, a Review row for a session finding, and real Checks | 7 |
| `bug-base-already-wrong` | A fix for behavior `main` already gets wrong (coupon rounding) uses bug.md: Failure cases, Trigger, Root cause, Fix, Proof, Review | 7 |
| `refactor-no-flow` | A pure refactor uses story.md with the Flow section deleted, shows the move as a tree or diff, and says no review ran | 5 |
| `repo-own-templates` | A repo's own `.github/PULL_REQUEST_TEMPLATE/story.md` replaces the bundled one, including its `SHOP-<n>:` title format | 4 |
| `revert-no-template` | A revert gets a few lines naming what, why and what next, with no template sections | 3 |

Every case also checks that no `<!-- -->` comment, placeholder or empty table row survives, and that the `gh` command uses `--body-file`.

## Results (iteration 1, one run per arm)

| Case | With plugin | Without |
| --- | --- | --- |
| `story-new-behavior` | 7/7 | 2/7 |
| `bug-base-already-wrong` | 7/7 | 5/7 |
| `refactor-no-flow` | 5/5 | 4/5 |
| `repo-own-templates` | 4/4 | 4/4 |
| `revert-no-template` | 3/3 | 2/3 |
| **Pass rate** | **100%** | **69%** |

`repo-own-templates` doesn't discriminate (plain Claude also finds the repo's template), but it guards the override against regressions.

## Running

```bash
# From the plugin root. --scaffold runs each case's scaffold.sh to build its repo.
claude plugin eval . --trust-plugin --scaffold --allow-tools Write,Bash --runs 1

# One case, keep the temp session for debugging:
claude plugin eval . --case bug-base-already-wrong --trust-plugin --scaffold \
  --allow-tools Write,Bash --runs 1 --keep-temp
```
