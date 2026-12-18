#!/usr/bin/env bash
# init.sh: connect Terraform to its state in S3. Needs STATE_BUCKET and AWS_REGION. Run it in the network folder.
set -euo pipefail
terraform init -input=false -no-color \
  -backend-config="bucket=$STATE_BUCKET" -backend-config="key=vpc/terraform.tfstate" \
  -backend-config="region=$AWS_REGION" -backend-config="encrypt=true" -backend-config="use_lockfile=true"
