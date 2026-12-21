"""Export orders to CSV."""
import csv
from decimal import Decimal

COLUMNS = ["id", "customer", "total"]


def export_orders(orders, out):
    """Write orders, a list of dicts, to the open file out, and a last row with the sum of their totals."""
    writer = csv.DictWriter(out, fieldnames=COLUMNS)
    writer.writeheader()
    for order in orders:
        writer.writerow({column: order[column] for column in COLUMNS})
    writer.writerow({"id": "", "customer": "Total", "total": str(sum(Decimal(o["total"]) for o in orders))})
