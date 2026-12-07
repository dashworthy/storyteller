<!--
A bug fix. Show the reviewer how the bug happens, where in the code it starts, and what happens now, in that order.
Skip the preamble and keep prose brief.
Pick the smallest view that makes each point clear, and place it next to the short text it supports.
Keep only the calls, files, settings, and boundaries the reviewer needs to see the bug and believe the fix.
Delete any section that doesn't apply, along with these comments.

Use when the base branch already does the wrong thing before this PR. New behavior, refactors and tooling use story.md.
Open this template with ?template=bug.md on the compare URL. From a script or agent, copy it to a file, fill it in,
and pass it to `gh pr create --body-file`: `--template` only works in an interactive editor.
-->

**Introduced by:** <PR or commit, or "unknown"> · **Found by:** <a customer report, monitoring, CI, review>

## Summary

<!-- A few sentences: what goes wrong, for which users or inputs, and what this PR changes. -->

## Failure cases

<!--
Every distinct way the bug shows up, not only the first one found. Vary what can vary: the input's type and shape
(text, number, blank, very large), the user's role or account, the locale, currency or timezone, the browser or
client, and old stored records. Include the nearby case that still works, when it shows where the bug's edge is.

One row per case. Before is what the app actually does (the value, the response, the error message). After is what
it does now.

| # | Scenario | Before | After |
| --- | --- | --- | --- |
| 1 | Checkout with a 10% coupon on a $9.95 cart | Charges $8.95 | Charges $8.96 |
| 2 | The same coupon on a $20.00 cart | Charges $18.00 | Unchanged |
| 3 | A 100% coupon | `500 Internal Server Error` | Order placed, charges $0.00 |

Give a case its own ### heading and numbered steps only when a row can't hold its setup.
-->

| # | Scenario | Before | After |
| --- | --- | --- | --- |
| 1 | | | |

## Screenshots

<!--
For any bug a user can see (a page, a component, an email, a PDF, a CLI's output), before and after side by side for
each visible failure case, both shots at the same size with the same data. Number the rows to match the failure cases.

| # | Before | After |
| --- | --- | --- |
| 1 | ![Cart total before](https://…) | ![Cart total after](https://…) |

Delete this section when the bug shows nothing on screen.
-->

## Trigger

<!--
The path from the entry point to the line that goes wrong, with file paths. Mark the step where it breaks, and say
which failure cases take this path. Choose the view that fits:

Runtime control flow → call tree

```text
CheckoutController::store (src/Http/CheckoutController.php)
  Cart::total (src/Checkout/Cart.php)
    applyCoupon
      floor($subtotal * (1 - $percent / 100) * 100) / 100    ← cases 1 and 3: floors instead of rounding
```

Logic or an algorithm → pseudocode

```text
take the subtotal in dollars as a float
multiply by the discount and floor to cents   ← drops the half cent instead of rounding it up
```
-->

## Root cause

<!-- One or two sentences: why that step is wrong. The cause, not the symptom. -->

## Fix

<!--
What changes, as a diff shaped to the topic: the call tree, the pseudocode, or the code itself. Show the whole
block instead when most of it is new.

```diff
 Cart::applyCoupon
-  floor the discounted float total to cents
+  work in integer cents, round half up once at the end
+  never go below zero
```
-->

## Breaking changes

<!--
A fix that changes a result some callers or stored records may rely on: what changes and what they need to do.
List each one in the changelog too, if the project keeps one. Delete this section when nothing breaks.
-->

## Proof

<!--
One regression test per failure case that can be tested. Each one fails without the fix and passes here: say how
you saw it fail. Name a case that has no test, and why.

- [x] `tests/Checkout/CartTest.php` › `it rounds a percentage coupon to the nearest cent`: case 1
-->

- [ ] `tests/...` › `it ...`: covers case <n>, fails without the fix with `<message>`

## Review

<!--
One row per finding from every review this PR ran (code review, security review, a reviewer's comments), including
the ones not applied, in the order the reviews ran. Group repeats of one finding into one row that lists every place.

Verified:
- A defect: **Confirmed**, naming the test that failed before the fix, or **Not reproduced** when no failing test
  could prove it.
- A suggestion (a simplification): **Suggestion**, with what was checked, such as every test staying green without
  changing what it asserts.

Outcome: **Fixed** (commit), **Applied** (the user approved it), **Declined** (by the user, with their reason),
**Follow-up** (left for its own PR), or **Not applied** (not reproduced, or it turned a test red).

A PR that ran no review replaces the table with one line saying so.
-->

| # | Review | Finding | Verified | Outcome |
| --- | --- | --- | --- | --- |
| 1 | | | | |

## Checks

<!-- Replace these with the project's real commands and results, e.g. the test runner's pass count and the linters CI runs. -->

- [ ] Tests: <command>, <n> passed
- [ ] Lint and static analysis: <command>
- [ ] Size: <n> changed lines, excluding tests (target under ~600)
