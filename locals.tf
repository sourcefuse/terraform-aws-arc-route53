locals {
  # Zone configuration
  zone_name    = var.name
  is_private   = var.zone_type == "private"
  vpc_required = local.is_private && var.vpc_id == null

  # Zone ID - from created zone or existing zone
  zone_id = var.create_zone ? aws_route53_zone.this[0].zone_id : data.aws_route53_zone.existing[0].zone_id

  # VPC associations
  primary_vpc = local.is_private && var.vpc_id != null ? [{
    vpc_id     = var.vpc_id
    vpc_region = var.vpc_region != null ? var.vpc_region : data.aws_region.current.id
  }] : []

  # Records processing
  records_with_alias = {
    for k, v in var.records : k => v
    if v.alias != null
  }

  records_without_alias = {
    for k, v in var.records : k => v
    if v.alias == null
  }

  # Health checks by type
  health_checks_endpoint = {
    for k, v in var.health_checks : k => v
    if contains(["HTTP", "HTTPS", "TCP", "HTTP_STR_MATCH", "HTTPS_STR_MATCH"], v.type)
  }

  health_checks_calculated = {
    for k, v in var.health_checks : k => v
    if v.type == "CALCULATED"
  }

  health_checks_cloudwatch = {
    for k, v in var.health_checks : k => v
    if v.type == "CLOUDWATCH_METRIC"
  }

  # Tags
  common_tags = merge(
    var.tags,
    {
      ManagedBy = "Terraform"
    }
  )

  zone_tags = merge(
    local.common_tags,
    var.zone_tags
  )
}
