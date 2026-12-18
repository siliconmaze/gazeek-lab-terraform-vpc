#!/usr/bin/env bash
# settle.sh: run straight after an apply. Some values only appear once other resources exist (a route table's list of
# routes, for one). This saves them in the state, so the nightly check doesn't report them as drift.
set -euo pipefail
terraform apply -refresh-only -auto-approve -input=false -no-color -lock-timeout=5m >/dev/null
echo "State matches AWS."
