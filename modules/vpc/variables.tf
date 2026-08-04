variable "name" {
  type = string
}

variable "cidr_block" {
  type = string
}

variable "az_count" {
  type    = number
  default = 2
}

variable "tier_count" {
  description = "How many subnet tiers per AZ: 1 = public only, 2 = public+private, 3 = public+private+data (isolated, no NAT route)"
  type        = number
  default     = 2
  validation {
    condition     = var.tier_count >= 1 && var.tier_count <= 3
    error_message = "tier_count must be 1, 2, or 3."
  }
}

variable "enable_nat_gateway" {
  description = "Whether to create a NAT Gateway for private subnet outbound access. Set false for a public-only (tier_count=1) network to save cost."
  type        = bool
  default     = true
}
