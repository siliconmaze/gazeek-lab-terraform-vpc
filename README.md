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

## Use it

| You want to | Do this |
|---|---|
| Change something | Open a pull request, read the plan, merge, approve |
| Change something that deletes | The same, with the `allow-destroy` label |
| Replace one resource | Actions, `rebuild`, `replace-one` |
| Rebuild or remove everything | Actions, `rebuild`, `rebuild-all` or `destroy-all`, and type `destroy` |
| Check for changes made by hand | Runs every night, or Actions, `drift` |

## Run it without GitHub

```bash
cd network
cp backend.hcl.example backend.hcl   # put your bucket's name in it
terraform init -backend-config=backend.hcl
terraform plan -out=my.tfplan
../scripts/check-plan.sh my.tfplan
```

## Cost

The VPC, subnets, route tables and internet gateway are free. NAT gateways are not, so `nat` is `none` unless you change it.

## Remove it

Run `rebuild` with `destroy-all`. Then empty the state bucket, every version included, and run `terraform destroy` in
`bootstrap`.
