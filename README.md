# Enterprise DDOS-Terraform-AWS

<p align="left">
  <img src="https://img.shields.io/badge/AWS-Cloud_Platform-ff9900?style=flat-square" alt="AWS" />
  <img src="https://img.shields.io/badge/Terraform-Infrastructure_as_Code-7b42f6?style=flat-square" alt="Terraform" />
  <img src="https://img.shields.io/badge/GitHub_Actions-CI%2FCD-2f81f7?style=flat-square" alt="GitHub Actions" />
  <img src="https://img.shields.io/badge/Security-Focused-d73a49?style=flat-square" alt="Security Focused" />
  <img src="https://img.shields.io/badge/License-MIT-2ea043?style=flat-square" alt="License MIT" />
</p>

**Author:** Mohamed Mohamed  
**Email:** mohamed0395@gmail.com

Terraform scaffolding for an enterprise-grade DDoS-resilient AWS deployment.

## Overview

This repository is a production-minded, security-first Terraform demo that addresses a common business problem: protecting internet-facing workloads from DDoS and abusive traffic using layered AWS defenses. It is designed as a safe-to-publish resume project for Cloud Security and DevSecOps audiences, not an enterprise SaaS.

## Architecture
![DDoS protection architecture](/docs/architecture/ddos_protection_architecture.png)
CloudFront is the public entry point using the default CloudFront domain, fronting an Application Load Balancer as the protected origin. AWS WAF (CloudFront scope) applies managed rules, rate limiting, and geo controls, while the backend workload runs as an ECS Fargate service in private subnets. Centralized logging captures both CloudFront standard logs and ALB access logs to S3. Shield Advanced is intentionally not enabled to avoid cost, and custom domains/ACM are intentionally excluded to reduce complexity.

## Security

The repository contains no hardcoded credentials or secrets, and both `terraform.tfvars` and `infra/backend.tf` are gitignored. Local and CI-based secret scanning is enforced with gitleaks and targeted pattern checks. IAM policies are scoped with least privilege where practical, and GitHub Actions uses OIDC for authentication without long-lived keys. All CI workflows are manual-only via `workflow_dispatch` to reduce accidental changes and keep the project safe to publish publicly.

## CI

GitHub Actions runs a manual-only workflow that performs Terraform formatting, validation, security scanning, and plan/apply execution. Authentication uses OIDC-based role assumption rather than stored AWS credentials, aligning with modern DevSecOps practices.

## Outcomes

- Secure cloud architecture design
- Terraform best practices
- Practical DDoS mitigation concepts
- DevSecOps guardrails suitable for real world teams

## Deployment Evidence

### Terraform Deployment
![Terraform apply](docs/screenshots/terraform-plan.png)

### Centralized Logging
![S3 logging bucket](docs/screenshots/s3-logs.png)

### Application Load Balancer Logging
![ALB access logs](docs/screenshots/alb-logging.png)

### Web Application Firewall Rules
![WAF rules](docs/screenshots/cloudfront-waf.png)
![WAF rules](docs/screenshots/waf.png)


## Quick start

1. Install prerequisites: `terraform`, `awscli`, `gitleaks`, and `docker`.
2. Export AWS credentials or use an authenticated profile.
3. Configure backend and variables:
   - Copy `infra/backend.tf.example` to `infra/backend.tf` and update placeholders.
   - Keep `infra/backend.tf` local only and never commit it.
   - Copy `infra/envs/dev/terraform.tfvars.example` to `infra/envs/dev/terraform.tfvars` and update placeholders.
4. Bootstrap remote state:
   - `./scripts/fmt.sh`
   - `./scripts/validate.sh`
   - `./scripts/plan.sh`
   - `./scripts/apply.sh`

## GitHub Actions setup

- After the IAM OIDC role is created, add a repository variable `AWS_ROLE_ARN` with the role ARN to enable the manual workflow in `.github/workflows/terraform-manual.yml`.

## No secrets policy

- Do not commit credentials, account IDs, private keys, tokens, or real domains.
- Use placeholder values like `123456789012`, `example.com`, and `REPLACE_ME`.
- Validate with `./scripts/scan.sh` before pushing.

## Security tool installs

- gitleaks: `brew install gitleaks` or `choco install gitleaks`
- trufflehog: `brew install trufflesecurity/trufflehog/trufflehog` or run via Docker as used in `./scripts/scan.sh`

## Security Checks Before Publish

```bash
gitleaks detect --source . --no-git --redact --verbose
trufflehog filesystem . --no-update
git grep -nE "AKIA|ASIA" -- .
git grep -nE "aws_secret_access_key" -- .
git grep -nE "PRIVATE KEY-----" -- .
git grep -nE "BEGIN RSA PRIVATE KEY" -- .
git grep -nE "x-amz-security-token" -- .
```

## Scripts

- `./scripts/fmt.sh` - Format Terraform
- `./scripts/validate.sh` - Validate Terraform
- `./scripts/plan.sh` - Create a plan
- `./scripts/apply.sh` - Apply the plan
- `./scripts/destroy.sh` - Destroy resources
- `./scripts/scan.sh` - Scan for secrets and risky patterns
