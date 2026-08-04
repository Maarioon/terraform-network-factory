terraform {
  required_providers { aws = { source = "hashicorp/aws", version = "~> 5.0" } }
}
provider "aws" { region = "us-east-1" }

# Produces a classic public+private (2-tier) VPC - e.g. for a web app
# with an app tier in private subnets behind a load balancer.
module "network" {
  source     = "../../modules/vpc"
  name       = "two-tier-example"
  cidr_block = "10.10.0.0/16"
  az_count   = 2
  tier_count = 2
}

output "vpc_id" { value = module.network.vpc_id }
output "public_subnet_ids" { value = module.network.public_subnet_ids }
output "private_subnet_ids" { value = module.network.private_subnet_ids }
