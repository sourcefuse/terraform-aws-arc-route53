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


# DNSSEC requires KMS key in us-east-1
resource "aws_kms_key" "dnssec" {
  customer_master_key_spec = "ECC_NIST_P256"
  key_usage                = "SIGN_VERIFY"
  deletion_window_in_days  = 7

  description = "Route 53 DNSSEC signing key for example.com"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "Enable IAM User Permissions"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
        }
        Action   = "kms:*"
        Resource = "*"
      },
      {
        Sid    = "Allow Route 53 DNSSEC Service"
        Effect = "Allow"
        Principal = {
          Service = "dnssec-route53.amazonaws.com"
        }
        Action = [
          "kms:DescribeKey",
          "kms:GetPublicKey",
          "kms:Sign"
        ]
        Resource = "*"
        Condition = {
          StringEquals = {
            "aws:SourceAccount" = data.aws_caller_identity.current.account_id
          }
          ArnLike = {
            "aws:SourceArn" = "arn:aws:route53:::hostedzone/*"
          }
        }
      },
      {
        Sid    = "Allow Route 53 DNSSEC to CreateGrant"
        Effect = "Allow"
        Principal = {
          Service = "dnssec-route53.amazonaws.com"
        }
        Action   = "kms:CreateGrant"
        Resource = "*"
        Condition = {
          Bool = {
            "kms:GrantIsForAWSResource" = true
          }
        }
      }
    ]
  })
}

data "aws_caller_identity" "current" {}

resource "aws_kms_alias" "dnssec" {
  name          = "alias/route53-dnssec-example"
  target_key_id = aws_kms_key.dnssec.key_id
}

module "tags" {
  source  = "sourcefuse/arc-tags/aws"
  version = "1.2.9"

  environment = "production"
  project     = "terraform-aws-arc-route53"

  extra_tags = {
    Example = "dnssec"
  }
}

module "route53_dnssec" {
  source = "../.."

  name    = "sfarcxample.com"
  comment = "DNSSEC-enabled hosted zone"

  # Enable DNSSEC
  enable_dnssec           = true
  dnssec_kms_key_arn      = aws_kms_key.dnssec.arn
  dnssec_signing_key_name = "example-com-dnssec"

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
  }

  tags = module.tags.tags
}
