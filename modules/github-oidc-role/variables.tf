variable "github_org" { type = string }
variable "github_repo" { type = string }

variable "create_provider" {
  type    = bool
  default = true
}

variable "apply_environment" {
  type    = string
  default = "dev"
}

variable "state_bucket_name" { type = string }

variable "plan_policy_arns" {
  type    = list(string)
  default = ["arn:aws:iam::aws:policy/ReadOnlyAccess"]
}

# EXERCISE: PowerUserAccess is a starting point. Tighten it (see README, exercise 6).
variable "apply_policy_arns" {
  type    = list(string)
  default = ["arn:aws:iam::aws:policy/PowerUserAccess"]
}
