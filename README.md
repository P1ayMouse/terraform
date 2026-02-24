# Terraform Infrastructure (AWS + Cloudflare)

Terraform project for provisioning a basic infrastructure stack:
- Cloudflare zone for the root domain
- delegated AWS Route53 hosted zone for a subdomain
- two EC2 instances: `web_server` and `app`
- DNS A records for both instances in Route53
- access rules required by the task

## What Is Created

1. `cloudflare_zone.root` - root domain in Cloudflare
2. `aws_route53_zone.delegated` - hosted zone for `<delegated_subdomain>.<cloudflare_domain>`
3. NS delegation from Cloudflare to Route53 for the subdomain
4. `aws_instance.web_server`
5. `aws_instance.app`
6. A records:
   - `web.<delegated_subdomain>.<cloudflare_domain>`
   - `app.<delegated_subdomain>.<cloudflare_domain>`

## Network Rules

- `web_server`:
  - `80/tcp` and `443/tcp` from `0.0.0.0/0`, `::/0`
  - `22/tcp` only from `admin_cidr_ipv4`
- `app`:
  - `8080/tcp` only from `web_server` (via security group)
  - `22/tcp` only from `admin_cidr_ipv4`

## Structure

- `infra` - Terraform code
- `infra/terraform.tfvars.example` - variables example

## Backend

This project uses a `local` backend:
- state: `infra/state/terraform.tfstate`

For local-backend security requirements:
- `terraform.tfstate*` and `terraform.tfvars` are not committed (`.gitignore`)
- Cloudflare token is not stored in files; pass it via env var only
- keep local disk encryption enabled (FileVault/LUKS/BitLocker)

## Quick Start

```bash
  cd infra
  cp terraform.tfvars.example terraform.tfvars
  export TF_VAR_cloudflare_api_token="<your_cloudflare_api_token>"
```

Fill in `terraform.tfvars`, then run:

```bash
  terraform init
  terraform plan
  terraform apply
```

## Required Variables

Set these in `terraform.tfvars`:
- `cloudflare_account_id`
- `cloudflare_domain`
- `ssh_public_key_path`
- `admin_cidr_ipv4`

Also set before running Terraform:
- `TF_VAR_cloudflare_api_token`

## Import Existing Cloudflare Zone

If the domain already exists in Cloudflare:

```bash
  terraform import cloudflare_zone.root <zone_id>
  terraform plan
```

## Useful Commands

```bash
  terraform output
  terraform state list
  terraform destroy
```

## Documentation

- [Terraform backend](https://developer.hashicorp.com/terraform/language/backend)
- [Terraform variables](https://developer.hashicorp.com/terraform/language/values/variables)
- [Terraform meta-arguments](https://developer.hashicorp.com/terraform/language/meta-arguments)
