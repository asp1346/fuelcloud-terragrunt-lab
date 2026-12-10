variable "name" { type = string }
variable "cidr_block" { type = string }

variable "az_count" {
  type    = number
  default = 2
}

variable "enable_nat" {
  type    = bool
  default = false
}

variable "flow_log_retention_days" {
  type    = number
  default = 30
}
