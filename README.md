# A VPC across two zones, run from GitHub Actions

Terraform for an Amazon VPC with public and private subnets in two Availability Zones, and the GitHub workflows to
change it, rebuild it, remove it, and find out when someone has changed it by hand. State lives in your own S3 bucket,
so there's no HCP Terraform account.

| Folder | What it is |
|---|---|
| `network/` | The VPC |
| `bootstrap/` | Run once: the state bucket and the two roles GitHub signs in to |
| `scripts/` | What the workflows run. You can run them yourself too |
| `.github/workflows/` | `plan`, `apply`, `rebuild` and `drift` |

## Set it up

Use an AWS account that has nothing else in it. The apply role can change every VPC in its Region.

Every machine used to run Terraform needs its own local AWS CLI configuration and credentials. AWS SSO is recommended,
but not required. You can use any valid AWS credential source; if using AWS SSO:

```bash
# Optional: configure AWS SSO with a named local profile.
#aws configure sso --profile YOUR-PROFILE
# Optional: sign in to AWS SSO for that profile.
#aws sso login --profile YOUR-PROFILE
# Optional: make this profile the default for subsequent AWS and Terraform commands.
export AWS_PROFILE=YOUR-PROFILE
# Verify that the active AWS credentials are valid.
aws sts get-caller-identity
```

```json
{
    "UserId": "AIDAxxxxxxxxxxxxxxxxxxx",
    "Account": "123456789012",
    "Arn": "arn:aws:iam::123456789012:user/xxxxxxxx"
}
```

For a profile containing long-lived access keys, use `aws configure --profile YOUR-PROFILE`. Do not copy
`AWS_ACCESS_KEY_ID` or `AWS_SECRET_ACCESS_KEY` values into this repository. Keep AWS credentials under `~/.aws/`
on the local machine and verify the active identity with `aws sts get-caller-identity`.

1. Create your own copy of this repo on GitHub, and clone it. Keep it public, or use GitHub Enterprise: on other plans a
   private repo can't make a person approve a change.
2. Create the bucket and roles:

   ```bash
   cd bootstrap
   terraform init
   terraform apply \
     -var state_bucket=YOUR-UNIQUE-BUCKET-NAME \
     -var github_subject_prefix="$(gh api repos/OWNER/REPO/actions/oidc/customization/sub --jq .sub_claim_prefix)"
   ```

   If it says GitHub's provider already exists, add `-var create_oidc_provider=false`.
3. In the GitHub repo's settings, add the three secrets and one variable that Terraform printed (leave off the
   `secret_` and `variable_` at the start of each name).
4. Create an environment called `network`. Add yourself as a required reviewer, and allow only the `main` branch to use it.
5. Create a label called `allow-destroy`.
6. Build the network: Actions, `apply`, **Run workflow**. When the plan is ready, open the run in a web browser, choose
   **Review deployments** and approve it. The GitHub phone app may not let you approve.

## Use it

| You want to | Do this |
|---|---|
| Change something | Open a pull request, read the plan, merge, approve |
| Change something that deletes | The same, with the `allow-destroy` label |
| Replace one resource | Actions, `rebuild`, `replace-one` |
| Rebuild or remove everything | Actions, `rebuild`, `rebuild-all` or `destroy-all`, and type `destroy` |
| Check for changes made by hand | Runs every night, or Actions, `drift` |

Only one run works at a time. A run that waits for approval holds up the ones behind it, the nightly check included.
GitHub can start the nightly check hours late.

## Run it without GitHub

The S3 backend does not move between machines automatically. On each machine that should share the state, copy
`backend.hcl.example` to `backend.hcl`, then set the existing state bucket name, key and Region. `backend.hcl` is
ignored by Git and must contain no AWS credentials. It only identifies the shared S3 state.

```bash
cd network
cp backend.hcl.example backend.hcl
# Edit bucket, key and region for the existing backend.
terraform init -reconfigure -backend-config=backend.hcl
terraform state list
terraform plan -out=my.tfplan
../scripts/check-plan.sh my.tfplan
```

Run these commands from `network/`: Terraform reads configuration only from the current directory. The `-reconfigure`
option replaces this machine's local backend settings with the existing S3 state configured in `backend.hcl`; it does
not create or change AWS resources. `terraform state list` verifies that Terraform found the shared existing state.
`terraform plan` calculates proposed changes, while `terraform apply` actually changes AWS resources.

To destroy every resource managed by this state from a local machine:

```bash
cd network
../scripts/destroy.sh destroy
```

The script requires explicit confirmation and refuses to run without the `destroy` argument or `CONFIRM=destroy`.

For normal destructive changes, prefer the pull-request approach: open a PR, inspect the Terraform plan, and add the
`allow-destroy` GitHub label if deletion or replacement is intentional. This provides a reviewable record and still
requires approval through the `network` environment before GitHub Actions applies the change. Use the local destroy
script only when deliberate whole-state destruction is needed outside the normal PR and approval workflow.

Make destructive Terraform changes on a feature branch rather than editing `main` directly:

```bash
git switch -c change-vpc
# Edit the Terraform configuration.
git add network
git commit -m "feat: change the VPC"
git push -u origin change-vpc
```

Open a pull request from `change-vpc` to `main`. GitHub Actions will show the plan in the PR. If the plan deletes or
replaces resources, review it and add the `allow-destroy` label. Merge it only after the expected change is approved;
the `apply` workflow on `main` will then wait for the `network` environment reviewer.

## Cost

The VPC, subnets, route tables and internet gateway are free. NAT gateways are not, so `nat` is `none` unless you change it.

## Versioning

This project uses Semantic Versioning. The current version is recorded in `VERSION`, and notable changes are listed in
`CHANGELOG.md`. Releases use tags in the form `vMAJOR.MINOR.PATCH`, for example `v0.1.0`.

## Remove it

Run `rebuild` with `destroy-all`, and turn off the `drift` workflow in the Actions tab. Then empty the state bucket,
every version included, and run `terraform destroy` in `bootstrap`.
