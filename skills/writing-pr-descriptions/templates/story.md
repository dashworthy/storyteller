<!--
Help the reviewer understand the change visually. Skip the preamble and keep prose brief.
Pick the smallest view that makes each point clear, and place it next to the short text it supports.
Keep only the calls, files, settings, and boundaries the reviewer needs.
You may use one view or several; you will rarely need all of them. Don't overwhelm the reader.
Delete any section that doesn't apply, along with these comments.

Use for a story slice, new or changed behavior, a refactor, or tooling (config, CI, docs, dependency bumps).
A fix for behavior the base branch already gets wrong uses bug.md.
Open this template with ?template=story.md on the compare URL. From a script or agent, copy it to a file, fill it in,
and pass it to `gh pr create --body-file`: `--template` only works in an interactive editor.
-->

**Slice:** N of M · **Depends on:** <PR, branch or change name, or "none">

## Summary

<!-- A few sentences: what changes, and why. -->

## Screenshots

<!--
For any change a user can see (a page, a component, an email, a PDF, a CLI's output), before and after side by side:
one row per screen or state that changed, both shots at the same size with the same data. Include the states the
change touches beyond the main one: empty, error, loading, a narrow screen, dark mode.

| Screen | Before | After |
| --- | --- | --- |
| Orders page, 3 orders | ![Orders page before](https://…) | ![Orders page after](https://…) |
| Orders page, no orders | ![Empty orders page before](https://…) | ![Empty orders page after](https://…) |

A screen that didn't exist before says "New" in the Before cell.
Delete this section when nothing a user can see changes.
-->

## Breaking changes

<!--
Every change to a public contract (an API request or response, a stored format, a config key, a CLI flag, a public
function's signature or result for existing input), with what a caller or stored record has to change. List each
one in the changelog too, if the project keeps one.

| Was | Now | What to change |
| --- | --- | --- |
| `GET /orders?status=open` | `GET /orders?state=open` | Rename the `status` query parameter to `state` |

Delete this section when nothing breaks.
-->

## Flow

<!--
One diagram for each user or data flow this PR introduces or changes, each under its own ### heading with one
sentence on when it runs. Use the domain's words (order, cart, payment, export, row), not class names. Keep node
labels to a few words, use <br/> to break lines, and put the details in a short list under the diagram.

### Checkout with a saved card

Runs when a signed-in customer pays with a card already on file.

```mermaid
flowchart TD
    A["Customer clicks<br/>Pay now"] --> B["Validate cart"]
    B --> C{"Stock available?"}
    C -- No --> D["Show out-of-stock<br/>items"]
    C -- Yes --> E["Charge saved card"]
    E --> F["Order confirmed,<br/>receipt emailed"]
```

Delete this section when the PR changes no flow (e.g. a refactor, tooling, docs or a dependency bump).
-->

## Changes

<!--
Choose the view that fits each point:

Behavior for different inputs → input and output table

| Input | Settings | Output |
| --- | --- | --- |
| 3 orders, `format=csv` | default columns | `orders.csv` with a header and 3 rows |
| 0 orders | any | header row only |
| an order note with a comma | any | the note quoted: `"Leave at door, ring bell"` |

An API contract → the request and response

```http
GET /api/orders/123
200 OK
{"id": 123, "state": "paid", "total": "42.50", "currency": "USD"}
```

Logic or an algorithm → pseudocode

```text
export(orders)
  write the header row
  for each order, oldest first
    quote any field holding a comma, quote or newline
    write the row
  stream the file to the browser
```

Runtime control flow → call tree

```text
OrdersController::export
  OrderQuery::forAccount
  CsvWriter::write
    CsvWriter::quote
```

File responsibility or a broad refactor → shallow file tree

```text
src/
├── Checkout/   # cart, payment and confirmation
├── Exports/    # CSV and PDF writers
└── Http/       # controllers and request validation
```

What changes, when the surrounding shape already exists → diff, shaped to the topic

```diff
 OrderResource
-  total: float
+  total: string     # decimal string, so cents never round
+  currency: string  # ISO 4217
```

Show the whole block instead when most of it is new, when leaving out context would hide ownership or order, or
when the reviewer needs to see the target shape.
-->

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

| # | Review | Finding | Verified | Outcome |
| --- | --- | --- | --- | --- |
| 1 | Code review | `CsvWriter.php:41`: a note holding a newline splits the row in two | **Confirmed**: `it quotes a note with a newline` failed first | **Fixed** in `a1b2c3d` |
| 2 | Security review | `OrdersController.php:58`: export reads another account's orders | **Not reproduced**: `OrderQuery::forAccount` scopes it first | **Not applied** |
| 3 | Code review | `CsvWriter.php:12`: build rows with a generator instead of an array | **Suggestion**: every test stays green | **Applied** |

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
