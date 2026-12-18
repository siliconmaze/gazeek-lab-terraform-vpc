#!/usr/bin/env bash
# drift-issue.sh <report file>: keep one GitHub issue that says what has drifted. CODE is drift.sh's exit code.
set -euo pipefail
title="Drift in the network"
number=$(gh issue list --state open --search "in:title \"$title\"" --json number,title \
  --jq "[.[] | select(.title == \"$title\")][0].number // empty")

if [ "$CODE" = 0 ]; then
  [ -z "$number" ] || gh issue close "$number" --comment "No drift now."
elif [ -n "$number" ]; then
  gh issue edit "$number" --body-file "$1" # an edit sends no new notification every night
else
  gh issue create --title "$title" --body-file "$1"
fi
