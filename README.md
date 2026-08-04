# Project 12: The Terraform Network Factory (VPC & Modular Setup)

One flexible, reusable Terraform VPC module that produces a 1-tier, 2-tier, or 3-tier network shape from the exact same source code — driven entirely by a single `tier_count` variable.

![Architecture Diagram](diagrams/architecture.svg)

---

## Table of Contents
- [Overview](#overview)
- [Problem Statement](#problem-statement)
- [How tier_count Drives the Shape](#how-tier_count-drives-the-shape)
- [Architecture](#architecture)
- [Repository Structure](#repository-structure)
- [Prerequisites](#prerequisites)
- [Step-by-Step Deployment Guide](#step-by-step-deployment-guide)
- [Testing the Factory](#testing-the-factory)
- [Security Design](#security-design)
- [What You'll Learn](#what-youll-learn)
- [Possible Extensions](#possible-extensions)
- [Cleanup](#cleanup)
- [License](#license)

---

## Overview

Most VPC modules assume a fixed shape (usually 2-tier: public + private). This project builds one module flexible enough to produce **1, 2, or 3 network tiers** from the same source, using Terraform's conditional resource counts (`count = condition ? N : 0`). A `tier_count = 1` deployment gets public subnets only; `tier_count = 2` adds private subnets behind a NAT Gateway; `tier_count = 3` adds a fully isolated "data" tier with no internet route at all, not even outbound via NAT — appropriate for a database tier that should never make an outbound call under any circumstance.

## Problem Statement

Maintaining separate VPC modules for "simple" and "complex" use cases means duplicated code and divergent bug fixes. This project shows the alternative: one well-designed module, parameterized enough to serve every shape your organization actually needs, so a fix or improvement made once benefits every consumer regardless of which tier count they use.

## How tier_count Drives the Shape

```hcl
resource "aws_subnet" "private" {
  count = var.tier_count >= 2 ? var.az_count : 0   # only created for 2-tier and up
  ...
}

resource "aws_subnet" "data" {
  count = var.tier_count >= 3 ? var.az_count : 0   # only created for 3-tier
  ...
}
```
Public subnets are always created; private and data subnets are conditionally created based on how high `tier_count` is set. This is the core Terraform pattern this project demonstrates: using `count` with a boolean condition to make entire groups of resources optional based on a single variable.

## Architecture

```
modules/vpc (tier_count variable)
     ├── examples/two-tier   (tier_count=2)  → Public + Private (NAT)
     └── examples/three-tier (tier_count=3)  → Public + Private (NAT) + Data (fully isolated)
```

See [`diagrams/architecture.svg`](diagrams/architecture.svg) for the visual version.

## Repository Structure

```
.
├── README.md
├── modules/
│   └── vpc/
│       ├── main.tf         # Conditional resources driven by tier_count
│       ├── variables.tf
│       └── outputs.tf
├── examples/
│   ├── two-tier/main.tf
│   └── three-tier/main.tf
└── diagrams/
    └── architecture.svg
```

## Prerequisites

- An AWS account with VPC permissions
- [Terraform](https://developer.hashicorp.com/terraform/install) v1.5+
- [AWS CLI v2](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html), configured

## Step-by-Step Deployment Guide

1. Clone the repo:
   ```bash
   git clone https://github.com/Maarioon/terraform-network-factory.git
   cd terraform-network-factory
   ```
2. Try the two-tier example:
   ```bash
   cd examples/two-tier
   terraform init
   terraform apply
   ```
3. Or the three-tier example:
   ```bash
   cd examples/three-tier
   terraform init
   terraform apply
   ```
4. Both call the exact same `modules/vpc` source — only their `main.tf` variable values differ.

## Testing the Factory

Run `terraform plan` in the two-tier example and note zero `data` subnets appear in the plan. Run it in the three-tier example and note both `private` **and** `data` subnets appear, plus the fact that the `data` subnets have no route table association to anything beyond the VPC's default (implicit) local route — confirming they truly have no path to the internet.

## Security Design

- Tier 3 "data" subnets are **not** merely private (routed via NAT) — they have literally no outbound internet route configured at all, the strictest possible isolation short of removing networking entirely.
- The module never opens a security group itself — networking (this module) and security group rules (left to the consuming project) are kept as separate concerns, so this module can be reused regardless of what security posture a given application needs.

## What You'll Learn

- Using `count` with conditional expressions to make entire resource groups optional in a single Terraform module
- Designing a module's variable interface for genuine reusability across differently-shaped needs, not just differently-sized ones
- The specific networking difference between "private" (NAT-routed, outbound-only) and "isolated/data" (no route at all) subnet tiers
- Structuring a Terraform repository with an `examples/` directory pattern, common in published Terraform Registry modules

## Possible Extensions

- Publish this module to the **Terraform Registry** (public or private) so other teams/projects can consume it by reference
- Add **VPC Flow Logs** as an optional module output
- Add support for **IPv6** dual-stack subnets as another factory dimension
- Add a **fourth example** combining this module with the `ec2-app` module from the [Automated Infrastructure Factory](https://github.com/Maarioon/automated-infrastructure-factory) project, showing the two projects composed together

## Cleanup

```bash
cd examples/two-tier && terraform destroy && cd ../..
cd examples/three-tier && terraform destroy && cd ../..
```

## License

This project is licensed under the MIT License — see [LICENSE](LICENSE) for details.
