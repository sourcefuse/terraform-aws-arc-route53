output "zone_id" {
  description = "The hosted zone ID"
  value       = module.route53_test.zone_id
}

output "record_names" {
  description = "Created record names"
  value       = module.route53_test.record_names
}

output "health_check_ids" {
  description = "Health check IDs"
  value       = module.route53_test.health_check_ids
}
