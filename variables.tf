# =============================================================================
# REQUIRED VARIABLES
# =============================================================================

variable "name" {
  description = "Name of the Route 53 hosted zone"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-\\.]*[a-z0-9]$", var.name))
    error_message = "Zone name must be a valid domain name."
  }
}

# =============================================================================
# HOSTED ZONE CONFIGURATION
# =============================================================================

variable "create_zone" {
  description = "Whether to create the Route 53 hosted zone"
  type        = bool
  default     = true
}

variable "zone_type" {
  description = "Type of hosted zone (public or private)"
  type        = string
  default     = "public"

  validation {
    condition     = contains(["public", "private"], var.zone_type)
    error_message = "Zone type must be either 'public' or 'private'."
  }
}

variable "comment" {
  description = "Comment for the hosted zone"
  type        = string
  default     = "Managed by Terraform"
}

variable "force_destroy" {
  description = "Whether to force destroy all records in the zone when deleting"
  type        = bool
  default     = false
}

variable "delegation_set_id" {
  description = "ID of the reusable delegation set to associate with the zone"
  type        = string
  default     = null
}

variable "enable_accelerated_recovery" {
  description = "Enable Route 53 Accelerated Recovery (60-minute RTO for public zones)"
  type        = bool
  default     = null
}

variable "vpc_id" {
  description = "VPC ID to associate with private hosted zone"
  type        = string
  default     = null
}

variable "vpc_region" {
  description = "VPC region (defaults to current region if not specified)"
  type        = string
  default     = null
}

variable "secondary_vpcs" {
  description = "List of secondary VPCs to associate with the hosted zone"
  type = list(object({
    vpc_id     = string
    vpc_region = optional(string)
  }))
  default = []
}

variable "vpc_association_authorizations" {
  description = "VPC association authorizations for cross-account VPC associations"
  type = map(object({
    vpc_id     = string
    vpc_region = optional(string)
  }))
  default = {}
}

variable "zone_timeouts" {
  description = "Timeouts for zone operations"
  type = object({
    create = optional(string)
    update = optional(string)
    delete = optional(string)
  })
  default = null
}

# =============================================================================
# DNS RECORDS CONFIGURATION
# =============================================================================

variable "records" {
  description = "Map of DNS records to create"
  type = map(object({
    type    = string
    ttl     = optional(number)
    records = optional(list(string))

    # Alias configuration
    alias = optional(object({
      name                   = string
      zone_id                = string
      evaluate_target_health = optional(bool, false)
    }))

    # Routing policies
    set_identifier = optional(string)

    # Weighted routing
    weighted_routing_policy = optional(object({
      weight = number
    }))

    # Latency routing
    latency_routing_policy = optional(object({
      region = string
    }))

    # Failover routing
    failover_routing_policy = optional(object({
      type = string # PRIMARY or SECONDARY
    }))

    # Geolocation routing
    geolocation_routing_policy = optional(object({
      continent   = optional(string)
      country     = optional(string)
      subdivision = optional(string)
    }))

    # Geoproximity routing
    geoproximity_routing_policy = optional(object({
      aws_region = optional(string)
      bias       = optional(number)
      coordinates = optional(list(object({
        latitude  = number
        longitude = number
      })))
      local_zone_group = optional(string)
    }))

    # CIDR routing
    cidr_routing_policy = optional(object({
      collection_id = string
      location_name = string
    }))

    # Multivalue answer routing
    multivalue_answer_routing_policy = optional(bool)

    # Health check
    health_check_id = optional(string)

    # Allow overwrite
    allow_overwrite = optional(bool, false)

    # Timeouts
    record_timeouts = optional(object({
      create = optional(string)
      update = optional(string)
      delete = optional(string)
    }))
  }))
  default = {}
}

# =============================================================================
# HEALTH CHECKS CONFIGURATION
# =============================================================================

variable "health_checks" {
  description = "Map of health checks to create"
  type = map(object({
    type                            = string # HTTP, HTTPS, TCP, CALCULATED, HTTP_STR_MATCH, HTTPS_STR_MATCH, CLOUDWATCH_METRIC
    resource_path                   = optional(string)
    fqdn                            = optional(string)
    ip_address                      = optional(string)
    port                            = optional(number)
    protocol                        = optional(string)
    failure_threshold               = optional(number, 3)
    request_interval                = optional(number, 30)
    measure_latency                 = optional(bool, false)
    enable_sni                      = optional(bool, true)
    search_string                   = optional(string)
    cloudwatch_alarm_name           = optional(string)
    cloudwatch_alarm_region         = optional(string)
    insufficient_data_health_status = optional(string, "Healthy")
    child_health_checks             = optional(list(string))
    child_healthcheck_threshold     = optional(number)
    disabled                        = optional(bool, false)
    invert_healthcheck              = optional(bool, false)
    routing_control_arn             = optional(string)
  }))
  default = {}
}

# =============================================================================
# DNSSEC CONFIGURATION
# =============================================================================

variable "enable_dnssec" {
  description = "Enable DNSSEC signing for the hosted zone"
  type        = bool
  default     = false
}

variable "dnssec_signing_key_name" {
  description = "Name for the DNSSEC key signing key"
  type        = string
  default     = null
}

variable "dnssec_kms_key_arn" {
  description = "ARN of KMS key for DNSSEC signing (must be in us-east-1)"
  type        = string
  default     = null
}

# =============================================================================
# TAGS
# =============================================================================

variable "tags" {
  description = "A map of tags to assign to resources"
  type        = map(string)
  default     = {}
}

variable "zone_tags" {
  description = "Additional tags specific to the hosted zone"
  type        = map(string)
  default     = {}
}
