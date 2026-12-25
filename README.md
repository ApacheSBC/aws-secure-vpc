# Secure AWS VPC — Terraform

A cloud security and infrastructure-as-code portfolio lab demonstrating a small AWS VPC, an explicitly public web server, restricted administrative access and automated security assertions. The configuration is validated with Terraform's mock AWS provider; no live AWS deployment is required or claimed.

[GitHub Actions evidence](https://github.com/ApacheSBC/aws-secure-vpc/actions) · [Architecture and threat boundaries](docs/architecture.md) · [Security policy](SECURITY.md)

## Scenario and objective

A fictional engineering team needs a tightly scoped demonstration web server. The objective is to show how a VPC, routing and security groups work together while enforcing a single trusted IPv4 source for SSH and basic EC2 hardening. The example deliberately uses one public subnet; it is not a production network design.

## Architecture

```mermaid
flowchart TD
    V["Public visitor"] -->|TCP 80| I["Internet gateway"]
    A["Trusted admin /32"] -->|TCP 22| I
    subgraph AWS["AWS target design (not provisioned)"]
        I --> R["Public route table"]
        subgraph VPC["VPC 10.0.0.0/16"]
            R --> S["Public subnet 10.0.1.0/24"]
            S --> SG["Security group: HTTP public; SSH /32"]
            SG --> E["EC2 Amazon Linux 2023 / nginx"]
            E --> D["Encrypted EBS root volume"]
            E --> M["IMDSv2 required / hop limit 1"]
        end
    end
    E -->|"TCP 80 / 443 only"| I
```

| Resource | Configuration |
|---|---|
| Region | London (`eu-west-2` default) |
| VPC and subnet | DNS enabled; configurable IPv4 CIDRs; dynamically selected availability zone |
| Route | Internet gateway with IPv4 default route |
| Security group | SSH from one IPv4 /32; public HTTP; outbound TCP 80 and 443 |
| EC2 | Dynamic Amazon Linux AMI selection; configurable key pair and instance type; bootstrap nginx |
| Storage and metadata | Encrypted root volume; IMDSv2 required; metadata hop limit 1 |
| Public IP | Explicitly requested by the demo instance only, not automatically assigned to every subnet instance |

## Run the validation

Requirements: Terraform 1.9.8, Git and network access to download the AWS provider (pinned to 5.100.0). No AWS account or credentials are needed; the test suite uses a mock provider.

```bash
git clone https://github.com/ApacheSBC/aws-secure-vpc.git
cd aws-secure-vpc
terraform fmt -check -recursive
terraform init -backend=false -input=false
terraform validate
terraform test
```

The example tfvars file uses a documentation-only IP and placeholder key pair. It is not a deployment instruction. Do not run `terraform apply` for this lab; real infrastructure would incur costs.

## Verified controls and tests

The test suite checks the planned network topology, the specific security group rules, volume encryption, IMDSv2, key-pair parameterisation and public IP assignment. Separate expected-failure tests reject open SSH access, subnet-wide access, IPv6 and invalid CIDR notation.

GitHub Actions runs formatting, validation and the mock tests on pull requests and main pushes. Review the [Actions page](https://github.com/ApacheSBC/aws-secure-vpc/actions) and test artifact for the exact commit. No live AWS reachability, bootstrap execution or service health is implied by a mock plan.

## Scope and limitations

Public HTTP is intentionally permitted for a non-sensitive web demonstration and is not encrypted. Outbound HTTP/HTTPS is port-limited but not destination-limited. EC2 has a public IP, so this is not a private application-tier architecture. TLS termination, private subnets, VPC flow logs, a remote backend and production monitoring are not implemented. They would be considered for a real deployment; they are not necessary for this focused demonstration.

For a separate portfolio project demonstrating remediation of multiple IaC scanner findings, see [IaC Security Scanning](https://github.com/ApacheSBC/iac-security-scanning).

## Repository layout

- `main.tf` — AWS VPC, routing, security group and EC2
- `variables.tf` — inputs with strict SSH CIDR validation
- `outputs.tf` — infrastructure outputs
- `terraform.tfvars.example` — example inputs only
- `tests/vpc_security.tftest.hcl` — cloud-free security and negative input tests
- `.github/workflows/terraform.yml` — continuous validation
- `docs/architecture.md` — security design and remediation record

Originally built as a portfolio project while studying cloud infrastructure, now verified to demonstrate the design without incurring cloud charges.
