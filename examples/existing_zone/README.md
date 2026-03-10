# Testing with Existing Route 53 Zone

This example shows how to test the module with your existing Route 53 hosted zone.

## Prerequisites

- Existing Route 53 hosted zone
- AWS credentials with permissions to modify the zone
- Your domain name

## Quick Start

### 1. Configure Your Domain

```bash
# Copy example variables
cp terraform.tfvars.example terraform.tfvars

# Edit with your domain
nano terraform.tfvars
```

**terraform.tfvars:**
```hcl
domain_name = "your-actual-domain.com"
```

### 2. Test

```bash
# Initialize
terraform init

# Review what will be created
terraform plan

# Apply (creates test records)
terraform apply

# Verify DNS
dig test-a.your-domain.com
dig test-cname.your-domain.com
dig test-weighted.your-domain.com

# Clean up
terraform destroy
```

## What This Tests

✅ **Basic Records:**
- A record: `test-a.your-domain.com`
- CNAME record: `test-cname.your-domain.com`
- TXT record: `test-txt.your-domain.com`

✅ **Advanced Routing:**
- Weighted routing: `test-weighted.your-domain.com` (70/30 split)

✅ **Health Checks (Optional):**
- Set `enable_health_checks = true` in terraform.tfvars

## Safety Features

- ✅ Uses `create_zone = false` (won't create new zone)
- ✅ Low TTL (60s) for quick testing
- ✅ Test subdomains only (test-*.your-domain.com)
- ✅ Easy cleanup with `terraform destroy`

## Verification

```bash
# Check records were created
aws route53 list-resource-record-sets \
  --hosted-zone-id $(terraform output -raw zone_id) \
  --query "ResourceRecordSets[?contains(Name, 'test-')]"

# Test DNS resolution
dig test-a.your-domain.com @8.8.8.8
nslookup test-cname.your-domain.com

# Test weighted routing (run multiple times)
for i in {1..10}; do
  dig test-weighted.your-domain.com +short
done
```

## Customization

### Add More Records

Edit `main.tf` and add to the `records` block:

```hcl
records = {
  # ... existing records ...

  "my-custom.${var.domain_name}" = {
    type    = "A"
    ttl     = 60
    records = ["192.0.2.100"]
  }
}
```

### Enable Health Checks

In `terraform.tfvars`:
```hcl
enable_health_checks = true
```

### Test Failover Routing

Add to `main.tf`:
```hcl
"test-failover.${var.domain_name}" = {
  type            = "A"
  ttl             = 60
  records         = ["192.0.2.10"]
  set_identifier  = "primary"
  health_check_id = module.route53_test.health_check_ids["test-health-check"]
  failover_routing_policy = {
    type = "PRIMARY"
  }
}
```

## Troubleshooting

### Zone Not Found
```bash
# Verify zone exists
aws route53 list-hosted-zones-by-name \
  --dns-name your-domain.com
```

### Record Already Exists
Add `allow_overwrite = true`:
```hcl
"test-a.${var.domain_name}" = {
  type            = "A"
  ttl             = 60
  records         = ["192.0.2.1"]
  allow_overwrite = true
}
```

### DNS Not Resolving
- Wait for TTL to expire (60 seconds)
- Check name servers: `dig NS your-domain.com`
- Verify record exists in AWS Console

## Clean Up

```bash
# Remove all test records
terraform destroy

# Verify cleanup
aws route53 list-resource-record-sets \
  --hosted-zone-id YOUR_ZONE_ID \
  --query "ResourceRecordSets[?contains(Name, 'test-')]"
```

## Cost

- ✅ No additional cost (using existing zone)
- ✅ Health checks: $0.50/month (if enabled)
- ✅ DNS queries: Negligible for testing

## Next Steps

1. Test basic records first
2. Enable health checks
3. Test advanced routing policies
4. Integrate into your infrastructure

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.3.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 5.0 |

## Providers

No providers.

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_route53_test"></a> [route53\_test](#module\_route53\_test) | ../.. | n/a |
| <a name="module_tags"></a> [tags](#module\_tags) | sourcefuse/arc-tags/aws | 1.2.6 |

## Resources

No resources.

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_aws_region"></a> [aws\_region](#input\_aws\_region) | AWS region | `string` | `"us-east-1"` | no |
| <a name="input_domain_name"></a> [domain\_name](#input\_domain\_name) | Your existing Route 53 domain name | `string` | `"arc-poc.link"` | no |
| <a name="input_enable_health_checks"></a> [enable\_health\_checks](#input\_enable\_health\_checks) | Enable health checks for testing | `bool` | `false` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name | `string` | `"testing"` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_health_check_ids"></a> [health\_check\_ids](#output\_health\_check\_ids) | Health check IDs |
| <a name="output_record_names"></a> [record\_names](#output\_record\_names) | Created record names |
| <a name="output_zone_id"></a> [zone\_id](#output\_zone\_id) | The hosted zone ID |
<!-- END_TF_DOCS -->
