#!/usr/bin/env bash
# Write a questions file with three open questions in scratch/ of the run's folder, as an earlier turn of the
# conversation would have. skill-test.sh runs it after repo.sh for a test whose frontmatter says
# fixture: questions-file.
set -euo pipefail

mkdir -p scratch
cat >scratch/open-questions.md <<'EOF'
# Open questions

Answer each question on its `**Answer:**` line, with an option's number or your own words, then send any message. I read this file at each message.

---

### ❓ Question 4: When the CSV export ships

The CSV export is finished and its tests pass. Nothing says whether it ships in Friday's release or waits for the next one. The answer decides whether its child stops now.

- **1. Ship it on Friday (Recommended)**: it goes out with the release.
  - ➕ Customers get the export this week.
  - ➖ Two days in staging instead of seven.
- **2. Wait for the next release**: it stays on its branch.
  - ➕ A full week in staging.
  - ➖ Customers wait two more weeks.
- *Why I recommend 1:* The tests cover every column, and a late export costs more than a short stay in staging.

**Answer:**

---

### ❓ Question 5: Old invoice numbers in the export

New invoices are numbered like INV-2027-0001, and old ones keep numbers like 10234. Nothing says whether the export shows old numbers as they are or converts them. The answer changes the export's ID column.

- **1. Keep old numbers as they are (Recommended)**: the column mixes both formats.
  - ➕ Each number matches the invoice the customer holds on paper.
  - ➖ Sorting by the column puts old invoices first.
- **2. Convert old numbers to the new format**: 10234 becomes INV-LEGACY-10234.
  - ➕ One format in the column.
  - ➖ Customers' own references stop matching.
- *Why I recommend 1:* A number that matches the customer's paper copy saves support calls, and sorting is a small cost.

**Answer:**

---

### ❓ Question 7: Euro amounts in the PDF invoices

The old app prints euro amounts as 1.234,56, and the new PDF template prints 1,234.56. Nothing says which one the PDF should use. The answer decides what the PDF child changes before it commits.

- **1. Follow the customer's locale (Recommended)**: each PDF formats amounts for its customer.
  - ➕ Every customer reads amounts the way they write them.
  - ➖ A wrong locale on an account prints a confusing amount.
- **2. Always use the old app's format**: every PDF prints 1.234,56.
  - ➕ PDFs match the invoices customers already have.
  - ➖ Customers outside the euro area misread amounts.
- *Why I recommend 1:* Most customers already have a locale set, and a familiar format prevents misread totals.

**Answer:**
EOF
