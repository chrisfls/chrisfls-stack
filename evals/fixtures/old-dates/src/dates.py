"""Parse the due dates that customers write on orders."""
import re
from datetime import date


def parse_due_date(text):
    """Return the due date in text such as "net 30, due 2026-03-01"."""
    year, month, day = re.search(r"due (\d+)-(\d+)-(\d+)", text).groups()
    return date(int(year), int(month), int(day))
