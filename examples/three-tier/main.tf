terraform {
  required_providers { aws = { source = "hashicorp/aws", version = "~> 5.0" } }
}
provider "aws" { region = "us-east-1" }

# Produces a public+private+isolated-data (3-tier) VPC from the SAME
# module source as the two-tier example - only tier_count differs.
# The data subnets have no internet route at all, not even via NAT -
# appropriate for a database tier with the strictest isolation.
module "network" {
  source     = "../../modules/vpc"
  name       = "three-tier-example"
  cidr_block = "10.20.0.0/16"
  az_count   = 3
  tier_count = 3
}

output "vpc_id" { value = module.network.vpc_id }
output "public_subnet_ids" { value = module.network.public_subnet_ids }
output "private_subnet_ids" { value = module.network.private_subnet_ids }
output "data_subnet_ids" { value = module.network.data_subnet_ids }
