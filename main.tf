data "aws_region" "current" {}

# =============================================================================
# DATA SOURCE FOR EXISTING ZONE
# =============================================================================

data "aws_route53_zone" "existing" {
  count = !var.create_zone ? 1 : 0

  name         = local.zone_name
  private_zone = local.is_private
}

# =============================================================================
# ROUTE 53 HOSTED ZONE
# =============================================================================

resource "aws_route53_zone" "this" {
  count = var.create_zone ? 1 : 0

  name                        = local.zone_name
  comment                     = var.comment
  force_destroy               = var.force_destroy
  delegation_set_id           = local.is_private ? null : var.delegation_set_id
  enable_accelerated_recovery = local.is_private ? null : var.enable_accelerated_recovery

  dynamic "vpc" {
    for_each = local.primary_vpc
    content {
      vpc_id     = vpc.value.vpc_id
      vpc_region = vpc.value.vpc_region
    }
  }

  dynamic "timeouts" {
    for_each = var.zone_timeouts != null ? [var.zone_timeouts] : []
    content {
      create = timeouts.value.create
      update = timeouts.value.update
      delete = timeouts.value.delete
    }
  }

  tags = local.zone_tags

  lifecycle {
    precondition {
      condition     = !local.vpc_required
      error_message = "VPC ID is required for private hosted zones."
    }
  }
}

# =============================================================================
# SECONDARY VPC ASSOCIATIONS
# =============================================================================

resource "aws_route53_zone_association" "secondary" {
  for_each = var.create_zone && local.is_private ? {
    for idx, vpc in var.secondary_vpcs : idx => vpc
  } : {}

  zone_id    = aws_route53_zone.this[0].zone_id
  vpc_id     = each.value.vpc_id
  vpc_region = each.value.vpc_region != null ? each.value.vpc_region : data.aws_region.current.id
}

# =============================================================================
# VPC ASSOCIATION AUTHORIZATION
# =============================================================================

resource "aws_route53_vpc_association_authorization" "this" {
  for_each = var.create_zone ? var.vpc_association_authorizations : {}

  zone_id    = aws_route53_zone.this[0].zone_id
  vpc_id     = each.value.vpc_id
  vpc_region = each.value.vpc_region != null ? each.value.vpc_region : data.aws_region.current.id
}

# =============================================================================
# DNSSEC
# =============================================================================

resource "aws_route53_key_signing_key" "this" {
  count = var.create_zone && var.enable_dnssec ? 1 : 0

  name                       = var.dnssec_signing_key_name != null ? var.dnssec_signing_key_name : local.zone_name
  hosted_zone_id             = aws_route53_zone.this[0].zone_id
  key_management_service_arn = var.dnssec_kms_key_arn

  lifecycle {
    precondition {
      condition     = var.dnssec_kms_key_arn != null
      error_message = "dnssec_kms_key_arn is required when enable_dnssec is true. KMS key must be in us-east-1 region."
    }
  }
}

resource "aws_route53_hosted_zone_dnssec" "this" {
  count = var.create_zone && var.enable_dnssec ? 1 : 0

  hosted_zone_id = aws_route53_key_signing_key.this[0].hosted_zone_id
}

# =============================================================================
# DNS RECORDS (NON-ALIAS)
# =============================================================================

resource "aws_route53_record" "this" {
  for_each = local.records_without_alias

  zone_id                          = local.zone_id
  name                             = each.key
  type                             = each.value.type
  ttl                              = each.value.ttl
  records                          = each.value.records
  set_identifier                   = each.value.set_identifier
  health_check_id                  = each.value.health_check_id
  multivalue_answer_routing_policy = each.value.multivalue_answer_routing_policy
  allow_overwrite                  = each.value.allow_overwrite

  dynamic "weighted_routing_policy" {
    for_each = each.value.weighted_routing_policy != null ? [each.value.weighted_routing_policy] : []
    content {
      weight = weighted_routing_policy.value.weight
    }
  }

  dynamic "latency_routing_policy" {
    for_each = each.value.latency_routing_policy != null ? [each.value.latency_routing_policy] : []
    content {
      region = latency_routing_policy.value.region
    }
  }

  dynamic "failover_routing_policy" {
    for_each = each.value.failover_routing_policy != null ? [each.value.failover_routing_policy] : []
    content {
      type = failover_routing_policy.value.type
    }
  }

  dynamic "geolocation_routing_policy" {
    for_each = each.value.geolocation_routing_policy != null ? [each.value.geolocation_routing_policy] : []
    content {
      continent   = geolocation_routing_policy.value.continent
      country     = geolocation_routing_policy.value.country
      subdivision = geolocation_routing_policy.value.subdivision
    }
  }

  dynamic "geoproximity_routing_policy" {
    for_each = each.value.geoproximity_routing_policy != null ? [each.value.geoproximity_routing_policy] : []
    content {
      aws_region       = geoproximity_routing_policy.value.aws_region
      bias             = geoproximity_routing_policy.value.bias
      local_zone_group = geoproximity_routing_policy.value.local_zone_group

      dynamic "coordinates" {
        for_each = geoproximity_routing_policy.value.coordinates != null ? geoproximity_routing_policy.value.coordinates : []
        content {
          latitude  = coordinates.value.latitude
          longitude = coordinates.value.longitude
        }
      }
    }
  }

  dynamic "cidr_routing_policy" {
    for_each = each.value.cidr_routing_policy != null ? [each.value.cidr_routing_policy] : []
    content {
      collection_id = cidr_routing_policy.value.collection_id
      location_name = cidr_routing_policy.value.location_name
    }
  }

  dynamic "timeouts" {
    for_each = each.value.record_timeouts != null ? [each.value.record_timeouts] : []
    content {
      create = timeouts.value.create
      update = timeouts.value.update
      delete = timeouts.value.delete
    }
  }

  lifecycle {
    precondition {
      condition     = each.value.ttl != null && each.value.records != null
      error_message = "TTL and records are required for non-alias records."
    }
  }
}

# =============================================================================
# DNS RECORDS (ALIAS)
# =============================================================================

resource "aws_route53_record" "alias" {
  for_each = local.records_with_alias

  zone_id                          = local.zone_id
  name                             = each.key
  type                             = each.value.type
  set_identifier                   = each.value.set_identifier
  health_check_id                  = each.value.health_check_id
  multivalue_answer_routing_policy = each.value.multivalue_answer_routing_policy
  allow_overwrite                  = each.value.allow_overwrite

  alias {
    name                   = each.value.alias.name
    zone_id                = each.value.alias.zone_id
    evaluate_target_health = each.value.alias.evaluate_target_health
  }

  dynamic "weighted_routing_policy" {
    for_each = each.value.weighted_routing_policy != null ? [each.value.weighted_routing_policy] : []
    content {
      weight = weighted_routing_policy.value.weight
    }
  }

  dynamic "latency_routing_policy" {
    for_each = each.value.latency_routing_policy != null ? [each.value.latency_routing_policy] : []
    content {
      region = latency_routing_policy.value.region
    }
  }

  dynamic "failover_routing_policy" {
    for_each = each.value.failover_routing_policy != null ? [each.value.failover_routing_policy] : []
    content {
      type = failover_routing_policy.value.type
    }
  }

  dynamic "geolocation_routing_policy" {
    for_each = each.value.geolocation_routing_policy != null ? [each.value.geolocation_routing_policy] : []
    content {
      continent   = geolocation_routing_policy.value.continent
      country     = geolocation_routing_policy.value.country
      subdivision = geolocation_routing_policy.value.subdivision
    }
  }

  dynamic "geoproximity_routing_policy" {
    for_each = each.value.geoproximity_routing_policy != null ? [each.value.geoproximity_routing_policy] : []
    content {
      aws_region       = geoproximity_routing_policy.value.aws_region
      bias             = geoproximity_routing_policy.value.bias
      local_zone_group = geoproximity_routing_policy.value.local_zone_group

      dynamic "coordinates" {
        for_each = geoproximity_routing_policy.value.coordinates != null ? geoproximity_routing_policy.value.coordinates : []
        content {
          latitude  = coordinates.value.latitude
          longitude = coordinates.value.longitude
        }
      }
    }
  }

  dynamic "cidr_routing_policy" {
    for_each = each.value.cidr_routing_policy != null ? [each.value.cidr_routing_policy] : []
    content {
      collection_id = cidr_routing_policy.value.collection_id
      location_name = cidr_routing_policy.value.location_name
    }
  }

  dynamic "timeouts" {
    for_each = each.value.record_timeouts != null ? [each.value.record_timeouts] : []
    content {
      create = timeouts.value.create
      update = timeouts.value.update
      delete = timeouts.value.delete
    }
  }
}

# =============================================================================
# HEALTH CHECKS (ENDPOINT)
# =============================================================================

resource "aws_route53_health_check" "endpoint" {
  for_each = local.health_checks_endpoint

  type                            = each.value.type
  resource_path                   = each.value.resource_path
  fqdn                            = each.value.fqdn
  ip_address                      = each.value.ip_address
  port                            = each.value.port
  failure_threshold               = each.value.failure_threshold
  request_interval                = each.value.request_interval
  measure_latency                 = each.value.measure_latency
  enable_sni                      = each.value.enable_sni
  search_string                   = each.value.search_string
  insufficient_data_health_status = each.value.insufficient_data_health_status
  disabled                        = each.value.disabled
  invert_healthcheck              = each.value.invert_healthcheck
  routing_control_arn             = each.value.routing_control_arn

  tags = merge(
    local.common_tags,
    {
      Name = each.key
    }
  )
}

# =============================================================================
# HEALTH CHECKS (CALCULATED)
# =============================================================================

resource "aws_route53_health_check" "calculated" {
  for_each = local.health_checks_calculated

  type                            = "CALCULATED"
  child_health_threshold          = each.value.child_healthcheck_threshold
  child_healthchecks              = each.value.child_health_checks
  insufficient_data_health_status = each.value.insufficient_data_health_status

  tags = merge(
    local.common_tags,
    {
      Name = each.key
    }
  )
}

# =============================================================================
# HEALTH CHECKS (CLOUDWATCH)
# =============================================================================

resource "aws_route53_health_check" "cloudwatch" {
  for_each = local.health_checks_cloudwatch

  type                            = "CLOUDWATCH_METRIC"
  cloudwatch_alarm_name           = each.value.cloudwatch_alarm_name
  cloudwatch_alarm_region         = each.value.cloudwatch_alarm_region
  insufficient_data_health_status = each.value.insufficient_data_health_status

  tags = merge(
    local.common_tags,
    {
      Name = each.key
    }
  )
}
