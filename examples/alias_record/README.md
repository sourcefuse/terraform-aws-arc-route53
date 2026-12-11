# Alias Record Example

This example demonstrates creating alias records for AWS services like ALB and CloudFront.

## Features

- Alias records for Application Load Balancer
- Alias records for CloudFront distribution
- Automatic health check evaluation

## Prerequisites

- An existing Application Load Balancer
- An existing CloudFront distribution

## Usage

Update the data sources with your actual resource names/IDs:

```hcl
data "aws_lb" "main" {
  name = "your-alb-name"
}

data "aws_cloudfront_distribution" "main" {
  id = "your-distribution-id"
}
```

Then run:

```bash
terraform init
terraform plan
terraform apply
```

## Outputs

- `record_names` - Map of created record FQDNs

## Clean Up

```bash
terraform destroy
```

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.17.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | ~> 6.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | 6.75.0 |

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_route53_alias"></a> [route53\_alias](#module\_route53\_alias) | ../.. | n/a |
| <a name="module_tags"></a> [tags](#module\_tags) | sourcefuse/arc-tags/aws | 1.2.9 |

## Resources

| Name | Type |
|------|------|
| [aws_cloudfront_distribution.main](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/cloudfront_distribution) | data source |
| [aws_lb.main](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/lb) | data source |

## Inputs

No inputs.

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_record_names"></a> [record\_names](#output\_record\_names) | n/a |
<!-- END_TF_DOCS -->
