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

data "aws_lb" "main" {
  name = "my-alb"
}

data "aws_cloudfront_distribution" "main" {
  id = "E1234567890ABC"
}

module "tags" {
  source  = "sourcefuse/arc-tags/aws"
  version = "1.2.9"

  environment = "production"
  project     = "terraform-aws-arc-route53"

  extra_tags = {
    Example = "alias-record"
  }
}

module "route53_alias" {
  source = "../.."

  name    = "example.com"
  comment = "Hosted zone with alias records"

  records = {
    "alb.example.com" = {
      type = "A"
      alias = {
        name                   = data.aws_lb.main.dns_name
        zone_id                = data.aws_lb.main.zone_id
        evaluate_target_health = true
      }
    }
    "cdn.example.com" = {
      type = "A"
      alias = {
        name                   = data.aws_cloudfront_distribution.main.domain_name
        zone_id                = data.aws_cloudfront_distribution.main.hosted_zone_id
        evaluate_target_health = false
      }
    }
  }

  tags = module.tags.tags
}
