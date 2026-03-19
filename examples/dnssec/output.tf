output "zone_id" {
  value = module.route53_dnssec.zone_id
}

output "name_servers" {
  value = module.route53_dnssec.name_servers
}

output "dnssec_key_signing_key_id" {
  value = module.route53_dnssec.dnssec_key_signing_key_id
}

output "dnssec_status" {
  value = module.route53_dnssec.dnssec_status
}

output "kms_key_id" {
  value = aws_kms_key.dnssec.id
}
