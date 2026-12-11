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
    Example = "basic"
  }
}

module "route53_basic" {
  source = "../.."

  name    = "example.com"
  comment = "Example public hosted zone"

  records = {
    "example.com" = {
      type    = "A"
      ttl     = 300
      records = ["192.0.2.1"]
    }
    "www.example.com" = {
      type    = "A"
      ttl     = 300
      records = ["192.0.2.1"]
    }
    "mail.example.com" = {
      type    = "MX"
      ttl     = 3600
      records = ["10 mail.example.com"]
    }
    "example.com-txt" = {
      type    = "TXT"
      ttl     = 300
      records = ["v=spf1 include:_spf.example.com ~all"]
    }
  }

  tags = module.tags.tags
}
