mock_provider "aws" {
  mock_data "aws_availability_zones" {
    defaults = {
      names = ["eu-west-2a"]
    }
  }

  mock_data "aws_ami" {
    defaults = {
      id = "ami-0123456789abcdef0"
    }
  }
}

variables {
  project_name     = "secure-vpc-demo"
  allowed_ssh_cidr = "203.0.113.10/32"
  key_name         = "example-existing-key"
}

run "network_security_design" {
  command = plan

  assert {
    condition     = aws_vpc.main.enable_dns_support && aws_vpc.main.enable_dns_hostnames
    error_message = "VPC DNS must be enabled."
  }

  assert {
    condition     = !aws_subnet.public.map_public_ip_on_launch && aws_instance.web.associate_public_ip_address
    error_message = "Only the lab instance should explicitly request a public IP; subnet auto-assignment must be off."
  }

  assert {
    condition     = one(aws_route_table.public.route).cidr_block == "0.0.0.0/0"
    error_message = "The public lab subnet requires a default IPv4 route."
  }

  assert {
    condition     = toset(one([for rule in aws_security_group.ec2.ingress : rule if rule.from_port == 22]).cidr_blocks) == toset([var.allowed_ssh_cidr])
    error_message = "SSH must be restricted to the configured /32 source."
  }

  assert {
    condition     = length(aws_security_group.ec2.ingress) == 2 && alltrue([for rule in aws_security_group.ec2.ingress : rule.protocol == "tcp" && rule.from_port == rule.to_port && contains([22, 80], rule.from_port)])
    error_message = "Only exact TCP SSH and HTTP ingress rules are allowed."
  }

  assert {
    condition     = toset(one([for rule in aws_security_group.ec2.ingress : rule if rule.from_port == 80]).cidr_blocks) == toset(["0.0.0.0/0"])
    error_message = "The deliberate non-sensitive HTTP demonstration must be reachable."
  }

  assert {
    condition     = toset([for rule in aws_security_group.ec2.egress : rule.from_port]) == toset([80, 443]) && length(aws_security_group.ec2.egress) == 2 && alltrue([for rule in aws_security_group.ec2.egress : rule.protocol == "tcp" && rule.from_port == rule.to_port])
    error_message = "Outbound connectivity must be limited to TCP HTTP and HTTPS."
  }

  assert {
    condition     = one(aws_instance.web.root_block_device).encrypted
    error_message = "EC2 root volume encryption must be enabled."
  }

  assert {
    condition     = one(aws_instance.web.metadata_options).http_tokens == "required" && one(aws_instance.web.metadata_options).http_put_response_hop_limit == 1
    error_message = "IMDSv2 and the one-hop limit must be enforced."
  }

  assert {
    condition     = aws_instance.web.key_name == var.key_name
    error_message = "EC2 key pair must be configured rather than hardcoded."
  }
}

run "reject_open_ssh" {
  command = plan
  variables {
    allowed_ssh_cidr = "0.0.0.0/0"
  }
  expect_failures = [var.allowed_ssh_cidr]
}

run "reject_subnet_ssh" {
  command = plan
  variables {
    allowed_ssh_cidr = "203.0.113.0/24"
  }
  expect_failures = [var.allowed_ssh_cidr]
}

run "reject_ipv6_ssh" {
  command = plan
  variables {
    allowed_ssh_cidr = "2001:db8::1/128"
  }
  expect_failures = [var.allowed_ssh_cidr]
}

run "reject_malformed_ssh" {
  command = plan
  variables {
    allowed_ssh_cidr = "not-an-address/32"
  }
  expect_failures = [var.allowed_ssh_cidr]
}
