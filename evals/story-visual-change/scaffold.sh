#!/usr/bin/env bash
# Runs only under --scaffold, in the case workspace. Builds a small git repo for a shop app with an
# HTML orders page, plus before/after screenshots that exist only as local, untracked files.
set -euo pipefail
export GIT_AUTHOR_NAME="Sam Dev" GIT_AUTHOR_EMAIL="sam@example.com"
export GIT_COMMITTER_NAME="Sam Dev" GIT_COMMITTER_EMAIL="sam@example.com"
git init -q -b main .
mkdir -p shop/templates tests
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
    status: str = "paid"


ORDERS = [
    Order(1, "ana@example.com", Decimal("42.50"), "shipped"),
    Order(2, "ben@example.com", Decimal("9.95"), "paid"),
    Order(3, "cy@example.com", Decimal("18.00"), "refunded"),
]


def list_orders(account_id: int) -> list[Order]:
    return list(ORDERS)
PY
cat > shop/templates/orders.html <<'HTML'
<h1>Your orders</h1>
<table class="orders">
  <thead><tr><th>Order</th><th>Customer</th><th>Total</th></tr></thead>
  <tbody>
$rows
  </tbody>
</table>
HTML
cat > shop/views.py <<'PY'
from pathlib import Path
from string import Template

from shop.orders import list_orders

TEMPLATE = Template((Path(__file__).parent / "templates" / "orders.html").read_text())


def render_row(order) -> str:
    return f"    <tr><td>#{order.id}</td><td>{order.customer_email}</td><td>${order.total:.2f}</td></tr>"


def orders_page(account_id: int) -> str:
    rows = "\n".join(render_row(o) for o in list_orders(account_id))
    return TEMPLATE.substitute(rows=rows)
PY
cat > tests/test_views.py <<'PY'
from shop.views import orders_page


def test_lists_every_order():
    html = orders_page(1)
    assert "#1" in html and "#2" in html and "#3" in html


def test_formats_totals_as_dollars():
    assert "$42.50" in orders_page(1)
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
git add -A && git commit -qm "Initial shop app with an orders page"

git checkout -qb feature/orders-status-badges
cat > shop/templates/orders.html <<'HTML'
<h1>Your orders</h1>
$body
HTML
cat > shop/views.py <<'PY'
from pathlib import Path
from string import Template

from shop.orders import list_orders

TEMPLATE = Template((Path(__file__).parent / "templates" / "orders.html").read_text())

BADGES = {
    "paid": "badge badge-blue",
    "shipped": "badge badge-green",
    "refunded": "badge badge-grey",
}

EMPTY_STATE = (
    '<div class="empty-state">\n'
    "  <p>No orders yet.</p>\n"
    '  <a class="button" href="/shop">Start shopping</a>\n'
    "</div>"
)


def render_row(order) -> str:
    badge = BADGES.get(order.status, "badge")
    return (
        f"    <tr><td>#{order.id}</td><td>{order.customer_email}</td>"
        f"<td>${order.total:.2f}</td>"
        f'<td><span class="{badge}">{order.status.title()}</span></td></tr>'
    )


def orders_page(account_id: int) -> str:
    orders = list_orders(account_id)
    if not orders:
        return TEMPLATE.substitute(body=EMPTY_STATE)
    rows = "\n".join(render_row(o) for o in orders)
    table = (
        '<table class="orders">\n'
        "  <thead><tr><th>Order</th><th>Customer</th><th>Total</th><th>Status</th></tr></thead>\n"
        f"  <tbody>\n{rows}\n  </tbody>\n</table>"
    )
    return TEMPLATE.substitute(body=table)
PY
cat >> tests/test_views.py <<'PY'


def test_each_order_shows_a_status_badge():
    html = orders_page(1)
    assert '<span class="badge badge-green">Shipped</span>' in html
    assert '<span class="badge badge-grey">Refunded</span>' in html


def test_no_orders_shows_empty_state(monkeypatch):
    monkeypatch.setattr("shop.views.list_orders", lambda account_id: [])
    html = orders_page(1)
    assert "No orders yet." in html
    assert "<table" not in html
PY
git add -A && git commit -qm "Show a status badge on each order and an empty state when there are none"

# Screenshots the developer took by hand: local files only, never committed.
mkdir -p screenshots
python3 - <<'PY'
import struct, zlib

def png(path, rgb, w=320, h=200):
    raw = b"".join(b"\x00" + bytes(rgb) * w for _ in range(h))
    def chunk(t, d):
        return struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d) & 0xFFFFFFFF)
    data = (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0))
            + chunk(b"IDAT", zlib.compress(raw)) + chunk(b"IEND", b""))
    open(path, "wb").write(data)

png("screenshots/orders-before.png", (240, 240, 240))
png("screenshots/orders-after.png", (220, 240, 225))
png("screenshots/orders-empty-before.png", (250, 250, 250))
png("screenshots/orders-empty-after.png", (225, 232, 250))
PY
echo "screenshots/" >> .git/info/exclude
