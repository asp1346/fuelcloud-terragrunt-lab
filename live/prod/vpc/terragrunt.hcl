include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  env = read_terragrunt_config(find_in_parent_folders("env.hcl")).locals
}

terraform {
  source = "${get_repo_root()}/modules/vpc"
}

inputs = {
  name       = "tg-lab-${local.env.environment}"
  cidr_block = local.env.vpc_cidr
  az_count   = 2
  enable_nat = false # a NAT gateway costs money; turn on only for a short test
}
