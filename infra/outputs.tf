output "delegated_zone" {
  description = "Route53 delegated zone FQDN"
  value = aws_route53_zone.delegated.name
}

output "delegated_zone_name_servers" {
  description = "NS records that are delegated from Cloudflare"
  value = aws_route53_zone.delegated.name_servers
}

output "web_server_public_ip" {
  value = aws_instance.web_server.public_ip
}

output "app_public_ip" {
  value = aws_instance.app.public_ip
}

output "web_record_fqdn" {
  value = aws_route53_record.web_a.fqdn
}

output "app_record_fqdn" {
  value = aws_route53_record.app_a.fqdn
}
