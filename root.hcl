# Root config: every unit includes this file (include "root" { path = find_in_parent_folders("root.hcl") })
locals {
  env_vars   = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  env        = local.env_vars.locals.environment
  region     = local.env_vars.locals.aws_region
  account_id = get_aws_account_id()
}

# State: one S3 bucket per account/region, one state file per unit (key = unit path).
# use_lockfile = native S3 locking (Terraform >= 1.11); no DynamoDB table needed.
remote_state {
  backend = "s3"
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }
  config = {
    bucket       = "tg-lab-tfstate-${local.account_id}-${local.region}"
    key          = "${path_relative_to_include()}/terraform.tfstate"
    region       = local.region
    encrypt      = true
    use_lockfile = true
  }
}

generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
provider "aws" {
  region = "${local.region}"

  default_tags {
    tags = {
      Environment = "${local.env}"
      ManagedBy   = "terragrunt"
      Project     = "tg-lab"
    }
  }
}
EOF
}
