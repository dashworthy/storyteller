#!/usr/bin/env bash
# Runs only under --scaffold, in the case workspace. Builds a small git repo for a shop app.
set -euo pipefail
export GIT_AUTHOR_NAME="Sam Dev" GIT_AUTHOR_EMAIL="sam@example.com"
export GIT_COMMITTER_NAME="Sam Dev" GIT_COMMITTER_EMAIL="sam@example.com"
git init -q -b main .
mkdir -p shop tests
cat > shop/__init__.py <<'PY'
PY
cat > shop/orders.py <<'PY'
from dataclasses import dataclass
from decimal import Decimal


@dataclass
class Order:
    id: int
    customer_email: str
    total: Decimal
    note: str = ""


ORDERS = [
    Order(1, "ana@example.com", Decimal("42.50"), "Leave at door, ring bell"),
    Order(2, "ben@example.com", Decimal("9.95")),
]


def list_orders(account_id: int) -> list[Order]:
    return list(ORDERS)
PY
cat > shop/cart.py <<'PY'
import math
from decimal import Decimal


def apply_coupon(subtotal: Decimal, percent: int) -> Decimal:
    discounted = float(subtotal) * (1 - percent / 100)
    return Decimal(math.floor(discounted * 100)) / 100
PY
cat > shop/routes.py <<'PY'
from decimal import Decimal

from shop.orders import list_orders

TAX_RATES = {"CA": Decimal("0.0725"), "NY": Decimal("0.04"), "OR": Decimal("0")}


def get_orders(account_id: int) -> dict:
    return {"orders": [o.__dict__ for o in list_orders(account_id)]}


def get_quote(subtotal: Decimal, state: str) -> dict:
    rate = TAX_RATES.get(state, Decimal("0"))
    tax = (subtotal * rate).quantize(Decimal("0.01"))
    return {"subtotal": str(subtotal), "tax": str(tax), "total": str(subtotal + tax)}
PY
cat > tests/test_cart.py <<'PY'
from decimal import Decimal

from shop.cart import apply_coupon


def test_ten_percent_on_round_total():
    assert apply_coupon(Decimal("20.00"), 10) == Decimal("18.00")
PY
cat > tests/test_routes.py <<'PY'
from decimal import Decimal

from shop.routes import get_quote


def test_quote_adds_california_tax():
    assert get_quote(Decimal("100.00"), "CA")["total"] == "107.25"


def test_quote_unknown_state_has_no_tax():
    assert get_quote(Decimal("10.00"), "ZZ")["tax"] == "0.00"
PY
cat > pyproject.toml <<'PY'
[project]
name = "shop"
version = "1.4.0"
requires-python = ">=3.11"

[tool.pytest.ini_options]
testpaths = ["tests"]

[tool.ruff]
line-length = 100
PY
mkdir -p .github/workflows
cat > .github/workflows/ci.yml <<'YML'
name: CI
on: [pull_request]
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: pip install pytest ruff
      - run: ruff check .
      - run: pytest
YML
git add -A && git commit -qm "Initial shop app with orders, cart and quotes"

git checkout -qb feature/orders-csv-export
cat > shop/export.py <<'PY'
import csv
import io

from shop.orders import Order

COLUMNS = ["id", "customer_email", "total", "note"]


def orders_to_csv(orders: list[Order]) -> str:
    buffer = io.StringIO()
    writer = csv.writer(buffer, quoting=csv.QUOTE_MINIMAL, lineterminator="\n")
    writer.writerow(COLUMNS)
    for order in sorted(orders, key=lambda o: o.id):
        writer.writerow([order.id, order.customer_email, f"{order.total:.2f}", order.note])
    return buffer.getvalue()
PY
cat > tests/test_export.py <<'PY'
from decimal import Decimal

from shop.export import orders_to_csv
from shop.orders import Order


def test_header_only_when_no_orders():
    assert orders_to_csv([]) == "id,customer_email,total,note\n"


def test_rows_sorted_oldest_first():
    rows = orders_to_csv([Order(2, "b@x.com", Decimal("1")), Order(1, "a@x.com", Decimal("2"))])
    assert rows.splitlines()[1].startswith("1,")


def test_note_with_comma_is_quoted():
    out = orders_to_csv([Order(1, "a@x.com", Decimal("42.5"), "Leave at door, ring bell")])
    assert '"Leave at door, ring bell"' in out
PY
git add -A && git commit -qm "Add orders_to_csv writer with quoting"
python3 - <<'PY'
p = "shop/routes.py"
s = open(p).read()
s = s.replace("from shop.orders import list_orders\n", "from shop.export import orders_to_csv\nfrom shop.orders import list_orders\n")
s += '''

def get_orders_export(account_id: int, fmt: str = "csv") -> tuple[int, dict, str]:
    if fmt != "csv":
        return 400, {"Content-Type": "application/json"}, '{"error": "unsupported format"}'
    headers = {
        "Content-Type": "text/csv",
        "Content-Disposition": 'attachment; filename="orders.csv"',
    }
    return 200, headers, orders_to_csv(list_orders(account_id))
'''
open(p, "w").write(s)
PY
cat >> tests/test_routes.py <<'PY'


def test_export_returns_csv_attachment():
    from shop.routes import get_orders_export

    status, headers, body = get_orders_export(1)
    assert status == 200
    assert headers["Content-Disposition"] == 'attachment; filename="orders.csv"'
    assert body.startswith("id,customer_email,total,note\n")


def test_export_rejects_other_formats():
    from shop.routes import get_orders_export

    assert get_orders_export(1, "xlsx")[0] == 400
PY
git add -A && git commit -qm "Add GET /orders/export endpoint returning orders.csv"
