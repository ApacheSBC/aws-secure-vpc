# Secure AWS VPC — Terraform

Automated AWS infrastructure built with Terraform, demonstrating Infrastructure as Code (IaC) and DevSecOps principles. Provisions a production-ready network environment with security built in from the ground up.

Built as a portfolio project while studying for the AWS Cloud Practitioner certification, transitioning into cybersecurity and cloud infrastructure after 25 years in electrical infrastructure.

## Architecture

```text
Internet
    |
    v
Internet Gateway
    |
    v
VPC (10.0.0.0/16)
└── Public Subnet (10.0.1.0/24)
    └── Security Group (least-privilege)
        └── EC2 Instance (Amazon Linux 2023, t3.micro)
```

**Region:** `eu-west-2` (London)

## What Gets Deployed

| Resource | Details |
| --- | --- |
| VPC | `10.0.0.0/16`, DNS enabled |
| Internet Gateway | Attached to VPC |
| Public Subnet | `10.0.1.0/24`, `eu-west-2a` |
| Route Table | `0.0.0.0/0` -> IGW |
| Security Group | SSH restricted, HTTP open |
| EC2 Instance | Amazon Linux 2023, `t3.micro`, nginx |

## Security Decisions

- **SSH locked to a single IP (`/32`)**: Port `22` is restricted to a specific trusted IP address, not open to `0.0.0.0/0`. This is one of the most common AWS misconfigurations and a known real-world attack vector.
- **IMDSv2 enforced**: The EC2 instance metadata service is configured with `http_tokens = "required"`, reducing SSRF exposure that could otherwise be used to steal instance IAM credentials.
- **No hardcoded values**: Configurable inputs are defined as Terraform variables. Sensitive values like allowed SSH CIDR live in `terraform.tfvars`, which is excluded from version control via `.gitignore`.
- **Consistent resource tagging**: Every resource is tagged with `Name` and `Project` using a locals block with `merge()`, making cost tracking and auditing easier.
- **Dynamic AMI resolution**: The EC2 instance resolves to the latest Amazon Linux 2023 AMI via a data source rather than a hardcoded AMI ID.
- **Dynamic AZ selection**: The subnet uses `data.aws_availability_zones` instead of hardcoding an Availability Zone, improving portability.

## Prerequisites

- Terraform `>= 1.5.0`
- AWS CLI configured with appropriate credentials
- An AWS key pair named `secure-vpc-key` in `eu-west-2`

## Usage

### 1) Clone the repo

```bash
git clone https://github.com/YOUR_USERNAME/aws-secure-vpc.git
cd aws-secure-vpc
```

### 2) Get your current public IP

```bash
curl -s https://checkip.amazonaws.com
```

### 3) Create `terraform.tfvars` (not committed to Git)

```hcl
allowed_ssh_cidr = "YOUR.IP.HERE/32"
project_name     = "secure-vpc-demo"
```

### 4) Deploy

```bash
terraform init
terraform plan
terraform apply
```

### 5) Verify

After `terraform apply`, Terraform outputs the instance public IP and DNS. Open the DNS in a browser; you should see the nginx default page, confirming the full network path works end to end.

```bash
# SSH into the instance
ssh -i ~/.ssh/secure-vpc-key.pem ec2-user@<PUBLIC_IP>
```

### 6) Tear down when done

AWS resources incur cost while running.

```bash
terraform destroy
```

## Project Structure

```text
aws-secure-vpc/
├── main.tf           # VPC, subnet, IGW, route table, SG, EC2
├── variables.tf      # All input variable definitions
├── outputs.tf        # Public IP, DNS, SSH command
├── terraform.tfvars  # Your values - not committed to Git
└── .gitignore        # Excludes state files and tfvars
```

## What I Learned

- How Terraform resource dependencies work (implicit references vs explicit `depends_on`)
- Why IMDSv2 matters and how SSRF attacks target the metadata endpoint
- The difference between security group ingress/egress rules and network ACLs
- How VPC routing works (the relationship between subnets, route tables, and the internet gateway)
- Why `/32` CIDR notation matters for least-privilege network access

## Next Steps

- [ ] Add a private subnet and NAT gateway
- [ ] Add an S3 bucket with a VPC endpoint (traffic stays inside AWS)
- [ ] Enable CloudTrail logging
- [ ] Add remote Terraform state via S3 + DynamoDB locking
- [ ] Convert to Terraform modules for reusability

## Author

Aaron - Transitioning into cybersecurity and cloud infrastructure

- LinkedIn
- GitHub
