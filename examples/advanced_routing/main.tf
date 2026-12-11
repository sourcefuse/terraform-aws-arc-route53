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
  region = "us-east-1"
}

module "tags" {
  source  = "sourcefuse/arc-tags/aws"
  version = "1.2.9"

  environment = "production"
  project     = "terraform-aws-arc-route53"

  extra_tags = {
    Example = "advanced-routing-updated"
  }
}

module "route53_advanced" {
  source = "../.."

  name    = "sfbfexample.com"
  comment = "Advanced routing policies with new features"

  # Health checks
  health_checks = {
    "primary-endpoint" = {
      type              = "HTTPS"
      fqdn              = "primary.example.com"
      port              = 443
      resource_path     = "/health"
      failure_threshold = 3
      request_interval  = 30
    }
    "secondary-endpoint" = {
      type              = "HTTPS"
      fqdn              = "secondary.example.com"
      port              = 443
      resource_path     = "/health"
      failure_threshold = 3
      request_interval  = 30
    }
  }

  records = {
    # Weighted routing
    "api-us-east-1.example.com" = {
      type           = "A"
      ttl            = 60
      records        = ["192.0.2.1"]
      set_identifier = "us-east-1"
      weighted_routing_policy = {
        weight = 70
      }
    }
    "api-us-west-2.example.com" = {
      type           = "A"
      ttl            = 60
      records        = ["192.0.2.2"]
      set_identifier = "us-west-2"
      weighted_routing_policy = {
        weight = 30
      }
    }

    # Failover routing
    "app-primary.example.com" = {
      type            = "A"
      ttl             = 60
      records         = ["192.0.2.10"]
      set_identifier  = "primary"
      health_check_id = module.route53_advanced.health_check_ids["primary-endpoint"]
      failover_routing_policy = {
        type = "PRIMARY"
      }
    }
    "app-secondary.example.com" = {
      type            = "A"
      ttl             = 60
      records         = ["192.0.2.20"]
      set_identifier  = "secondary"
      health_check_id = module.route53_advanced.health_check_ids["secondary-endpoint"]
      failover_routing_policy = {
        type = "SECONDARY"
      }
    }

    # Latency-based routing
    "global-us-east-1.example.com" = {
      type           = "A"
      ttl            = 60
      records        = ["192.0.2.100"]
      set_identifier = "latency-us-east-1"
      latency_routing_policy = {
        region = "us-east-1"
      }
    }
    "global-eu-west-1.example.com" = {
      type           = "A"
      ttl            = 60
      records        = ["192.0.2.101"]
      set_identifier = "latency-eu-west-1"
      latency_routing_policy = {
        region = "eu-west-1"
      }
    }

    # Geolocation routing
    "geo-us.example.com" = {
      type           = "A"
      ttl            = 300
      records        = ["192.0.2.200"]
      set_identifier = "geo-us"
      geolocation_routing_policy = {
        country = "US"
      }
    }
    "geo-eu.example.com" = {
      type           = "A"
      ttl            = 300
      records        = ["192.0.2.201"]
      set_identifier = "geo-eu"
      geolocation_routing_policy = {
        continent = "EU"
      }
    }

    # NEW: Geoproximity routing
    "geoprox-us-east.example.com" = {
      type           = "A"
      ttl            = 60
      records        = ["192.0.2.210"]
      set_identifier = "geoprox-us-east"
      geoproximity_routing_policy = {
        aws_region = "us-east-1"
        bias       = 10
      }
    }
    "geoprox-us-west.example.com" = {
      type           = "A"
      ttl            = 60
      records        = ["192.0.2.211"]
      set_identifier = "geoprox-us-west"
      geoproximity_routing_policy = {
        aws_region = "us-west-2"
        bias       = -5
      }
    }

    # NEW: Multivalue answer routing
    "multi-1.example.com" = {
      type                             = "A"
      ttl                              = 60
      records                          = ["192.0.2.220"]
      set_identifier                   = "multi-1"
      multivalue_answer_routing_policy = true
      health_check_id                  = module.route53_advanced.health_check_ids["primary-endpoint"]
    }
    "multi-2.example.com" = {
      type                             = "A"
      ttl                              = 60
      records                          = ["192.0.2.221"]
      set_identifier                   = "multi-2"
      multivalue_answer_routing_policy = true
      health_check_id                  = module.route53_advanced.health_check_ids["secondary-endpoint"]
    }
  }

  tags = module.tags.tags
}
