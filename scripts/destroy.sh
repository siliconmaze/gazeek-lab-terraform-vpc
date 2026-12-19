#!/usr/bin/env bash
# destroy.sh: destroy every resource managed by this Terraform state.
# Pass CONFIRM=destroy or run: scripts/destroy.sh destroy
set -euo pipefail

confirm=${CONFIRM:-${1:-}}
if [ "$confirm" != "destroy" ]; then
  echo "Nothing was changed. Pass 'destroy' as an argument or set CONFIRM=destroy." >&2
  exit 1
fi

terraform destroy \
  -auto-approve \
  -input=false \
  -no-color \
  -lock-timeout=5m
