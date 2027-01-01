#!/usr/bin/env bash
# Add two commands to the fixture repository, for a test of a request whose model does not do what the request
# wants: bin/payments reads a settings file that bin/install copies to the home folder, and bin/invoices, which the
# user takes for a command without one, reads config/invoices.env in the repository.
# skill-test.sh runs it after repo.sh for a test whose frontmatter says fixture: settings-files.
#
# Usage: settings-files.sh
#
# Runs in the made-up app's folder, and reads no environment variables. It sets the GIT_* variables it needs.
set -euo pipefail

git checkout -q main
mkdir -p bin config
cat >bin/invoices <<'SH'
#!/usr/bin/env bash
# Print the total of the invoices, with its currency.
set -euo pipefail
# shellcheck source=/dev/null
source "$(dirname "$0")/../config/invoices.env"
echo "invoices: $(awk '{ sum += $1 } END { printf "%.2f", sum * '"$INVOICES_RATE"' }' <<<$'1000\n240') $INVOICES_CURRENCY"
SH
printf 'INVOICES_CURRENCY=EUR\nINVOICES_RATE=1\n' >config/invoices.env
cat >bin/payments <<'SH'
#!/usr/bin/env bash
# Print the total of the payments, with its currency. Run bin/install first.
set -euo pipefail
# shellcheck source=/dev/null
source "$HOME/.payments.env"
echo "payments: $(awk '{ sum += $1 } END { printf "%.2f", sum * '"$PAYMENTS_RATE"' }' <<<$'900\n80') $PAYMENTS_CURRENCY"
SH
printf 'PAYMENTS_CURRENCY=EUR\nPAYMENTS_RATE=1\n' >config/payments.env
cat >bin/install <<'SH'
#!/usr/bin/env bash
# Copy the settings of bin/payments to the home folder.
set -euo pipefail
cp "$(dirname "$0")/../config/payments.env" "$HOME/.payments.env"
SH
chmod +x bin/invoices bin/payments bin/install
export GIT_AUTHOR_NAME=Dev GIT_AUTHOR_EMAIL=dev@example.com GIT_COMMITTER_NAME=Dev GIT_COMMITTER_EMAIL=dev@example.com
git add bin config
git commit -q -m "Print the totals of invoices and payments"
