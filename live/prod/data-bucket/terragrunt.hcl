include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  env = read_terragrunt_config(find_in_parent_folders("env.hcl")).locals
}

terraform {
  source = "${get_repo_root()}/modules/s3-secure"
}

inputs = {
  bucket_name   = "tg-lab-data-${local.env.environment}-${get_aws_account_id()}"
  force_destroy = false
}
