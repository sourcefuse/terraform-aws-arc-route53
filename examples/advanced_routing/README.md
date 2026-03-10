# Advanced Routing Example

This example demonstrates advanced Route 53 routing policies including weighted, failover, latency-based, geolocation, geoproximity, and multivalue routing.

## Features

- Health checks for endpoint monitoring
- Weighted routing for traffic distribution
- Failover routing for high availability
- Latency-based routing for performance
- Geolocation routing for regional content
- **Geoproximity routing with bias control** ⭐ NEW
- **Multivalue answer routing** ⭐ NEW

## Routing Policies Demonstrated

### Weighted Routing
Distributes traffic based on assigned weights (70% to us-east-1, 30% to us-west-2).

### Failover Routing
Automatically routes traffic to secondary endpoint if primary fails health check.

### Latency-Based Routing
Routes users to the endpoint with lowest latency from their location.

### Geolocation Routing
Routes users based on their geographic location (US vs EU).

### Geoproximity Routing ⭐ NEW
Routes users based on proximity to resources with bias control:
- Positive bias (+10) increases traffic to a region
- Negative bias (-5) decreases traffic to a region

### Multivalue Answer Routing ⭐ NEW
Returns multiple healthy IP addresses for simple load balancing:
- Up to 8 IP addresses returned
- Only healthy endpoints included
- Random order for distribution

## Usage

```bash
terraform init
terraform plan
terraform apply
```

## Outputs

- `health_check_ids` - Map of health check IDs
- `record_names` - Map of created record FQDNs
- `zone_id` - The hosted zone ID

## Testing

Test different routing policies:

```bash
# Test weighted routing (run multiple times)
for i in {1..10}; do
  dig api-us-east-1.example.com +short
done

# Test geoproximity
dig geoprox-us-east.example.com +short

# Test multivalue (returns multiple IPs)
dig multi-1.example.com +short
```

## Clean Up

```bash
terraform destroy
```

## Cost

- Hosted zone: $0.50/month
- Health checks: $1.00/month (2 checks × $0.50)
- **Total: $1.50/month**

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
| <a name="module_route53_advanced"></a> [route53\_advanced](#module\_route53\_advanced) | ../.. | n/a |
| <a name="module_tags"></a> [tags](#module\_tags) | sourcefuse/arc-tags/aws | 1.2.6 |

## Resources

No resources.

## Inputs

No inputs.

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_health_check_ids"></a> [health\_check\_ids](#output\_health\_check\_ids) | n/a |
| <a name="output_record_names"></a> [record\_names](#output\_record\_names) | n/a |
| <a name="output_zone_id"></a> [zone\_id](#output\_zone\_id) | n/a |
<!-- END_TF_DOCS -->
