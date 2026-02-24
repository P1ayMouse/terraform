variable "aws_region" {
  description = "AWS region where infrastructure will be created"
  type = string
  default = "eu-central-1"
}

variable "cloudflare_api_token" {
  description = "Cloudflare API token"
  type = string
  sensitive = true
}

variable "cloudflare_account_id" {
  description = "Cloudflare account ID"
  type = string
}

variable "cloudflare_domain" {
  description = "Root domain in Cloudflare, for example example.com"
  type = string
}

variable "delegated_subdomain" {
  description = "Subdomain delegated to Route53, for example dev"
  type = string
  default = "dev"
}

variable "instance_type" {
  description = "Instance type for both EC2 instances"
  type = string
  default = "t3.micro"
}

variable "ssh_key_name" {
  description = "AWS key pair name"
  type = string
  default = "terraform-key"
}

variable "ssh_public_key_path" {
  description = "Absolute path to SSH public key file"
  type = string
}

variable "admin_cidr_ipv4" {
  description = "IPv4 CIDR allowed for SSH access to both servers"
  type = string
}
