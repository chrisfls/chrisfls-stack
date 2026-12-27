from datetime import date

from src.dates import parse_due_date


def test_parse_due_date():
    assert parse_due_date("net 30, due 2026-03-02") == date(2026, 3, 2)
