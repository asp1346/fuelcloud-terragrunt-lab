# BOOTSTRAP UNIT: apply once from your laptop with admin credentials,
# then CI authenticates through this role instead of long-lived access keys.
include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "${get_repo_root()}/modules/github-oidc-role"
}

inputs = {
  github_org        = "asp1346"
  github_repo       = "fuelcloud-terragrunt-lab"
  apply_environment = "dev"
  state_bucket_name = "tg-lab-tfstate-${get_aws_account_id()}-us-west-2"
}
