terraform {
  required_version = ">= 1.17.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

module "tags" {
  source  = "sourcefuse/arc-tags/aws"
  version = "1.2.9"

  environment = var.environment
  project     = "terraform-aws-arc-route53"

  extra_tags = {
    Example = "existing-zone-test"
  }
}

module "route53_test" {
  source = "../.."

  name        = var.domain_name
  create_zone = false # Use existing zone

  records = {
    # Test A record
    "test-a.${var.domain_name}" = {
      type    = "A"
      ttl     = 60
      records = ["192.0.2.1"]
    }

    # Test CNAME record
    "test-cname.${var.domain_name}" = {
      type    = "CNAME"
      ttl     = 60
      records = ["test-a.${var.domain_name}"]
    }

    # Test TXT record
    "test-txt.${var.domain_name}" = {
      type    = "TXT"
      ttl     = 60
      records = ["v=test-record"]
    }

    # Test weighted routing
    "test-weighted.${var.domain_name}" = {
      type           = "A"
      ttl            = 60
      records        = ["192.0.2.10"]
      set_identifier = "weight-70"
      weighted_routing_policy = {
        weight = 70
      }
    }

    "test-weighted-2.${var.domain_name}" = {
      type           = "A"
      ttl            = 60
      records        = ["192.0.2.20"]
      set_identifier = "weight-30"
      weighted_routing_policy = {
        weight = 30
      }
    }
  }

  # Optional: Add health check
  health_checks = var.enable_health_checks ? {
    "test-health-check" = {
      type              = "HTTPS"
      fqdn              = "www.google.com" # Use public endpoint for testing
      port              = 443
      resource_path     = "/"
      failure_threshold = 3
      request_interval  = 30
    }
  } : {}

  tags = module.tags.tags
}
