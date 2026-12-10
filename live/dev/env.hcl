locals {
  environment        = "dev"
  aws_region         = "us-west-2"
  vpc_cidr           = "10.10.0.0/16"
  kubernetes_version = "1.33" # EXERCISE: replace with a version EKS currently supports
}
