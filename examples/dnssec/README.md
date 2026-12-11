# DNSSEC Example

This example demonstrates enabling DNSSEC for a Route 53 hosted zone.

## Features

- DNSSEC signing with KMS key
- Automatic key signing key creation
- Secure DNS resolution

## Prerequisites

- AWS account
- KMS key permissions

## What Gets Created

1. **KMS Key** (in us-east-1)
   - Customer master key spec: ECC_NIST_P256
   - Key usage: SIGN_VERIFY
   - For DNSSEC signing

2. **Route 53 Hosted Zone**
   - With DNSSEC enabled
   - Key signing key configured

3. **DNS Records**
   - Basic A records

## Usage

```bash
terraform init
terraform plan
terraform apply
```

## Verify DNSSEC

```bash
# Get DS records to add to parent zone
aws route53 get-dnssec \
  --hosted-zone-id $(terraform output -raw zone_id)

# Test DNSSEC validation
dig example.com +dnssec
```

## Important Notes

- KMS key **must** be in us-east-1 region
- DNSSEC adds ~$1/month cost (KMS key + signing)
- DS records must be added to parent zone (domain registrar)

## Clean Up

```bash
terraform destroy
```

## Cost

- KMS key: ~$1/month
- Hosted zone: $0.50/month
- DNSSEC signing: Included
- **Total: ~$1.50/month**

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
| <a name="module_route53_dnssec"></a> [route53\_dnssec](#module\_route53\_dnssec) | ../.. | n/a |
| <a name="module_tags"></a> [tags](#module\_tags) | sourcefuse/arc-tags/aws | 1.2.9 |

## Resources

| Name | Type |
|------|------|
| [aws_kms_alias.dnssec](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kms_alias) | resource |
| [aws_kms_key.dnssec](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kms_key) | resource |
| [aws_caller_identity.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/caller_identity) | data source |

## Inputs

No inputs.

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_dnssec_key_signing_key_id"></a> [dnssec\_key\_signing\_key\_id](#output\_dnssec\_key\_signing\_key\_id) | n/a |
| <a name="output_dnssec_status"></a> [dnssec\_status](#output\_dnssec\_status) | n/a |
| <a name="output_kms_key_id"></a> [kms\_key\_id](#output\_kms\_key\_id) | n/a |
| <a name="output_name_servers"></a> [name\_servers](#output\_name\_servers) | n/a |
| <a name="output_zone_id"></a> [zone\_id](#output\_zone\_id) | n/a |
<!-- END_TF_DOCS -->
