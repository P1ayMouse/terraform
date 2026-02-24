data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

data "aws_ami" "ubuntu" {
  most_recent = true
  owners = ["099720109477"]

  filter {
    name = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name = "virtualization-type"
    values = ["hvm"]
  }
}

locals {
  delegated_zone_name = "${var.delegated_subdomain}.${var.cloudflare_domain}"
  subnet_id = sort(data.aws_subnets.default.ids)[0]
}

resource "cloudflare_zone" "root" {
  account_id = var.cloudflare_account_id
  zone = var.cloudflare_domain
}

resource "aws_route53_zone" "delegated" {
  name = local.delegated_zone_name
}

resource "cloudflare_record" "delegation_ns" {
  for_each = toset(aws_route53_zone.delegated.name_servers)

  zone_id = cloudflare_zone.root.id
  name = var.delegated_subdomain
  type = "NS"
  content = each.value
  ttl = 300
}

resource "aws_key_pair" "main" {
  key_name = var.ssh_key_name
  public_key = file(var.ssh_public_key_path)
}

resource "aws_security_group" "web_server" {
  name = "web-server-sg"
  description = "web_server access rules"
  vpc_id = data.aws_vpc.default.id

  ingress {
    from_port = 80
    to_port = 80
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }

  ingress {
    from_port = 443
    to_port = 443
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }

  ingress {
    from_port = 22
    to_port = 22
    protocol = "tcp"
    cidr_blocks = [var.admin_cidr_ipv4]
  }

  egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }
}

resource "aws_security_group" "app" {
  name = "app-sg"
  description = "app access rules"
  vpc_id = data.aws_vpc.default.id

  ingress {
    from_port = 8080
    to_port = 8080
    protocol = "tcp"
    security_groups = [aws_security_group.web_server.id]
  }

  ingress {
    from_port = 22
    to_port = 22
    protocol = "tcp"
    cidr_blocks = [var.admin_cidr_ipv4]
  }

  egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }
}

resource "aws_instance" "web_server" {
  ami = data.aws_ami.ubuntu.id
  instance_type = var.instance_type
  subnet_id = local.subnet_id
  associate_public_ip_address = true
  key_name = aws_key_pair.main.key_name
  vpc_security_group_ids = [aws_security_group.web_server.id]

  tags = {
    Name = "web_server"
  }
}

resource "aws_instance" "app" {
  ami = data.aws_ami.ubuntu.id
  instance_type = var.instance_type
  subnet_id = local.subnet_id
  associate_public_ip_address = true
  key_name = aws_key_pair.main.key_name
  vpc_security_group_ids = [aws_security_group.app.id]

  tags = {
    Name = "app"
  }
}

resource "aws_route53_record" "web_a" {
  zone_id = aws_route53_zone.delegated.zone_id
  name = "web"
  type = "A"
  ttl = 300
  records = [aws_instance.web_server.public_ip]
}

resource "aws_route53_record" "app_a" {
  zone_id = aws_route53_zone.delegated.zone_id
  name = "app"
  type = "A"
  ttl = 300
  records = [aws_instance.app.public_ip]
}
