include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  env = read_terragrunt_config(find_in_parent_folders("env.hcl")).locals
}

terraform {
  source = "${get_repo_root()}/modules/eks-cluster"
}

dependency "vpc" {
  config_path = "../vpc"

  # Lets `plan` / `run --all plan` work before the VPC exists. Never used for apply.
  mock_outputs = {
    vpc_id             = "vpc-00000000"
    private_subnet_ids = ["subnet-00000001", "subnet-00000002"]
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
}

inputs = {
  name               = "tg-lab-${local.env.environment}"
  kubernetes_version = local.env.kubernetes_version
  private_subnet_ids = dependency.vpc.outputs.private_subnet_ids
  public_endpoint    = false
}
