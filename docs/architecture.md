# Architecture and security decisions

## Trust boundaries

```mermaid
flowchart LR
    subgraph Internet
        V["Visitors"]
        A["Trusted IPv4 /32"]
    end
    subgraph VPC["Single public-subnet lab"]
        SG["EC2 security group"]
        N["nginx demo (no private data)"]
        M["Instance metadata"]
        E["Encrypted EBS volume"]
        SG --> N
        N --- E
        N --- M
    end
    V -->|HTTP 80| SG
    A -->|SSH 22| SG
    N -->|"HTTP / HTTPS only"| Internet
```

| Risk | Control | Residual limitation |
|---|---|---|
| Broad remote administration | Terraform rejects non-IPv4-/32 SSH input; planned SSH rule uses the value | Key pair and true source identity require operational verification |
| Unplanned public IP exposure | Subnet auto-assignment disabled; demo instance opts in | Public test instance is deliberately exposed |
| Unencrypted storage | Root volume encryption explicitly enabled | No customer-managed encryption key or backup policy |
| Metadata credential abuse | IMDSv2 required and one-hop limit | Not a complete SSRF defence |
| Unrestricted egress | Only TCP 80/443 allowed for bootstrap | Destinations unrestricted; no real egress filtering or proxy |
| Insecure public HTTP | No sensitive payload is intended | Plain HTTP remains deliberate; TLS required before real use |
| Accidental cloud changes | No CI credentials, backend or apply step; mock-provider tests only | Mocked plans cannot prove deployed behaviour |

## Remediation record

The original repository was a public web-server Terraform demonstration. It described production readiness and single-IP SSH without enforcing that input, enabled public IP assignment across the subnet and allowed all outbound traffic.

This revision enforces the SSH input contract, explicitly assigns a public IP only to the demonstration instance, restricts egress, parameterises the key pair, requires encrypted storage and tightens metadata configuration. CI verifies the intended resource configuration and rejects invalid SSH inputs.

Review the Actions test log for the exact reviewed commit. The provider is mocked, so no actual AWS cloud configuration has been tested. There is intentionally no deployment, operational monitoring or expanded network topology.
