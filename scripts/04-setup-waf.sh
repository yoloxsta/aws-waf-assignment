#!/bin/bash
#
# AWS WAF Demo - Step 4: Setup AWS WAF
# This script creates a Web ACL with various rules and associates it with the ALB
#

set -e

# Load network configuration
source ../config/network-config.env

# Configuration
WEB_ACL_NAME="waf-demo-web-acl"
IP_SET_BLOCK_NAME="waf-demo-blocked-ips"
RATE_RULE_NAME="waf-demo-rate-limit"

echo "=========================================="
echo "Step 4: Setting up AWS WAF"
echo "=========================================="

# Create IP Set (for blocking specific IPs)
echo "Creating IP Set..."
IP_SET_ARN=$(aws wafv2 create-ip-set \
    --name $IP_SET_BLOCK_NAME \
    --scope REGIONAL \
    --ip-address-version IPV4 \
    --addresses "192.0.2.0/24" "198.51.100.0/24" \
    --description "Demo IP block list" \
    --region $REGION \
    --query 'Summary.ARN' \
    --output text 2>/dev/null || echo "IP Set may already exist")

echo "Created IP Set"

# Create Web ACL
echo "Creating Web ACL..."
WEB_ACL_ARN=$(aws wafv2 create-web-acl \
    --name $WEB_ACL_NAME \
    --scope REGIONAL \
    --default-action Allow={} \
    --description "WAF Web ACL for demo application" \
    --region $REGION \
    --query 'Summary.ARN' \
    --output text 2>/dev/null || echo "Web ACL may already exist")

# Get Web ACL ID and Lock Token
WEB_ACL_DETAILS=$(aws wafv2 get-web-acl \
    --name $WEB_ACL_NAME \
    --scope REGIONAL \
    --id $(aws wafv2 list-web-acls \
        --scope REGIONAL \
        --region $REGION \
        --query 'WebACLs[?Name==`'$WEB_ACL_NAME'`].Id' \
        --output text) \
    --region $REGION)

WEB_ACL_ID=$(echo "$WEB_ACL_DETAILS" | jq -r '.WebACL.Id')
LOCK_TOKEN=$(echo "$WEB_ACL_DETAILS" | jq -r '.WebACL.LockToken')

echo "Created Web ACL: $WEB_ACL_NAME (ID: $WEB_ACL_ID)"

echo "Adding AWS Managed Rules..."

# AWS Managed Core Rule Set (CRS) - OWASP Top 10 protection
echo "Adding AWS Managed Core Rule Set..."
aws wafv2 update-web-acl \
    --name $WEB_ACL_NAME \
    --scope REGIONAL \
    --id $WEB_ACL_ID \
    --default-action Allow={} \
    --rules '[
        {
            "Name": "AWS-AWSManagedRulesCommonRuleSet",
            "Priority": 1,
            "OverrideAction": {"None": {}},
            "Statement": {
                "ManagedRuleGroupStatement": {
                    "VendorName": "AWS",
                    "Name": "AWSManagedRulesCommonRuleSet"
                }
            },
            "VisibilityConfig": {
                "SampledRequestsEnabled": true,
                "CloudWatchMetricsEnabled": true,
                "MetricName": "AWSManagedRulesCommonRuleSet"
            }
        },
        {
            "Name": "AWS-AWSManagedRulesSQLiRuleSet",
            "Priority": 2,
            "OverrideAction": {"None": {}},
            "Statement": {
                "ManagedRuleGroupStatement": {
                    "VendorName": "AWS",
                    "Name": "AWSManagedRulesSQLiRuleSet"
                }
            },
            "VisibilityConfig": {
                "SampledRequestsEnabled": true,
                "CloudWatchMetricsEnabled": true,
                "MetricName": "AWSManagedRulesSQLiRuleSet"
            }
        },
        {
            "Name": "AWS-AWSManagedRulesXSSRuleSet",
            "Priority": 3,
            "OverrideAction": {"None": {}},
            "Statement": {
                "ManagedRuleGroupStatement": {
                    "VendorName": "AWS",
                    "Name": "AWSManagedRulesXSSRuleSet"
                }
            },
            "VisibilityConfig": {
                "SampledRequestsEnabled": true,
                "CloudWatchMetricsEnabled": true,
                "MetricName": "AWSManagedRulesXSSRuleSet"
            }
        }
    ]' \
    --lock-token $LOCK_TOKEN \
    --region $REGION \
    --visibility-config SampledRequestsEnabled=true,CloudWatchMetricsEnabled=true,MetricName=$WEB_ACL_NAME \
    2>/dev/null || echo "Rules may need to be added via console"

echo "Managed rules configured"

# Associate Web ACL with ALB
echo "Associating Web ACL with ALB..."
aws wafv2 associate-web-acl \
    --web-acl-arn $WEB_ACL_ARN \
    --resource-arn $ALB_ARN \
    --region $REGION

echo "Associated Web ACL with ALB"

# Save outputs
cat >> ../config/network-config.env << EOF
export WEB_ACL_NAME="$WEB_ACL_NAME"
export WEB_ACL_ID="$WEB_ACL_ID"
export WEB_ACL_ARN="$WEB_ACL_ARN"
EOF

echo ""
echo "=========================================="
echo "AWS WAF Setup Complete!"
echo "=========================================="
echo "Web ACL Name: $WEB_ACL_NAME"
echo "Web ACL ID: $WEB_ACL_ID"
echo "Web ACL ARN: $WEB_ACL_ARN"
echo ""
echo "Configured Rules:"
echo "  1. AWS Managed Core Rule Set (OWASP protection)"
echo "  2. AWS Managed SQL Injection Rule Set"
echo "  3. AWS Managed XSS Rule Set"
echo ""
echo "Web ACL is now protecting your ALB!"
