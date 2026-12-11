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

data "aws_vpc" "main" {
  filter {
    name   = "tag:Name"
    values = ["arc-poc-vpc"]
  }
}

module "tags" {
  source  = "sourcefuse/arc-tags/aws"
  version = "1.2.9"

  environment = "production"
  project     = "terraform-aws-arc-route53"

  extra_tags = {
    Example = "private-zone"
  }
}

module "route53_private" {
  source = "../.."

  name      = "sfarcinternal.example.com"
  zone_type = "private"
  comment   = "Private hosted zone for internal services"

  vpc_id = data.aws_vpc.main.id

  records = {
    "db.internal.example.com" = {
      type    = "A"
      ttl     = 300
      records = ["10.0.1.100"]
    }
    "api.internal.example.com" = {
      type    = "CNAME"
      ttl     = 300
      records = ["internal-api.us-east-1.elb.amazonaws.com"]
    }
  }

  tags = module.tags.tags
}
