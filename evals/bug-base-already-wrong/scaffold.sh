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

git checkout -qb fix/coupon-rounding
cat > shop/cart.py <<'PY'
from decimal import ROUND_HALF_UP, Decimal


def apply_coupon(subtotal: Decimal, percent: int) -> Decimal:
    cents = subtotal * 100 * (100 - percent) / 100
    rounded = cents.quantize(Decimal("1"), rounding=ROUND_HALF_UP)
    return max(rounded, Decimal("0")) / 100
PY
cat > tests/test_cart.py <<'PY'
from decimal import Decimal

from shop.cart import apply_coupon


def test_ten_percent_on_round_total():
    assert apply_coupon(Decimal("20.00"), 10) == Decimal("18.00")


def test_rounds_half_cent_up():
    assert apply_coupon(Decimal("9.95"), 10) == Decimal("8.96")


def test_full_discount_is_zero():
    assert apply_coupon(Decimal("12.34"), 100) == Decimal("0")
PY
git add -A && git commit -qm "Round percentage coupons to the nearest cent instead of flooring"
