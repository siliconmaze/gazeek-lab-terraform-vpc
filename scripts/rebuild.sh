#!/usr/bin/env bash
# rebuild.sh: ACTION is replace-one (with ADDRESS), rebuild-all or destroy-all (with CONFIRM=destroy).
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
opts=(-auto-approve -input=false -no-color -lock-timeout=5m)

if [ "$ACTION" != "replace-one" ] && [ "${CONFIRM:-}" != "destroy" ]; then
  echo "Nothing was changed. Type destroy in the confirm box to go ahead."
  exit 1
fi

case "$ACTION" in
  replace-one)
    # -replace quietly does nothing for an address that doesn't exist, so check first
    terraform state list | grep -xF -- "$ADDRESS" >/dev/null || { echo "Not in the state: $ADDRESS"; exit 1; }
    terraform apply "${opts[@]}" "-replace=$ADDRESS"
    ;;
  rebuild-all)
    terraform destroy "${opts[@]}"
    terraform apply "${opts[@]}"
    ;;
  destroy-all)
    terraform destroy "${opts[@]}"
    exit 0
    ;;
  *)
    echo "Unknown action: $ACTION"
    exit 2
    ;;
esac
"$here/settle.sh"
