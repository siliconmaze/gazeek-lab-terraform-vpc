#!/usr/bin/env bash
# check-plan.sh <plan file>: say what a saved plan will do, and stop if it deletes anything.
# Set ALLOW_DESTROY=true to let deletions through. Run it in the folder the plan was made in.
set -euo pipefail

if [ "$#" -ne 1 ]; then
  echo "Usage: ../scripts/check-plan.sh <plan file>" >&2
  exit 1
fi
if [ ! -f "$1" ]; then
  echo "Stopped: plan file not found: $1" >&2
  exit 1
fi

plan=$(terraform show -json "$1")

list() { jq -r "[.resource_changes[]? | select(.change.actions | $1) | .address] | sort | .[] | \"- \" + ." <<<"$plan"; }
added=$(list '. == ["create"]')
updated=$(list '. == ["update"]')
replaced=$(list 'index("create") != null and index("delete") != null')
deleted=$(list '. == ["delete"]')

show() { [ -z "$2" ] || printf '**%s**\n\n%s\n\n' "$1" "$2"; }
show "Add" "$added"
show "Change in place" "$updated"
show "Replace (delete, then create)" "$replaced"
show "Delete" "$deleted"
[ -n "$added$updated$replaced$deleted" ] || echo "No changes."

if [ -n "$replaced$deleted" ] && [ "${ALLOW_DESTROY:-false}" != "true" ]; then
  echo "Stopped: this plan deletes something. If that's intended, add the allow-destroy label."
  exit 1
fi
