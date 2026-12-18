#!/usr/bin/env bash
# drift.sh: has anything changed outside Terraform? Exit 0: no. Exit 2: yes. Anything else: the check itself failed.
# Run it in the folder with the Terraform files.
set -euo pipefail
terraform plan -refresh-only -input=false -no-color -lock-timeout=5m -out=drift.tfplan >/dev/null
trap 'rm -f drift.tfplan' EXIT

report=$(terraform show -json drift.tfplan | jq -r '
  .resource_drift // [] | map(
    .change as $c
    | if $c.actions == ["delete"] then "- `\(.address)` was deleted"
      else "- `\(.address)` changed: " + ([$c.after | keys[] | select($c.before[.] != $c.after[.]) | "`\(.)`"] | join(", "))
      end) | .[]')

if [ -z "$report" ]; then
  echo "No drift."
  exit 0
fi
echo "$report"
exit 2
