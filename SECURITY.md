# Security policy

This repository is a non-production AWS network security demonstration.

The automated Terraform test suite checks intended configuration and negative SSH input cases using the mock AWS provider. Failing formatting, validation or tests fail CI. It does not check live AWS resources, account permissions, real connectivity or production readiness.

Public HTTP and the lab instance's public IP are deliberate. Do not use this configuration for private data or a production service without an appropriate reviewed architecture. Cloud credentials and state files must never be committed; no apply is executed in CI.

Report sensitive issues privately to the repository owner; avoid including passwords, private keys or real addresses in public issues.
