# Basic Public Hosted Zone Example

This example demonstrates creating a basic public Route 53 hosted zone with common DNS records.

## Features

- Public hosted zone
- A records for root and www
- MX record for email
- TXT record for SPF

## Usage

```bash
terraform init
terraform plan
terraform apply
```

## Outputs

- `zone_id` - The hosted zone ID
- `name_servers` - Name servers to configure at your domain registrar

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

No providers.

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_route53_basic"></a> [route53\_basic](#module\_route53\_basic) | ../.. | n/a |
| <a name="module_tags"></a> [tags](#module\_tags) | sourcefuse/arc-tags/aws | 1.2.9 |

## Resources

No resources.

## Inputs

No inputs.

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_name_servers"></a> [name\_servers](#output\_name\_servers) | n/a |
| <a name="output_zone_id"></a> [zone\_id](#output\_zone\_id) | n/a |
<!-- END_TF_DOCS -->
