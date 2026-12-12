#!/bin/bash
#
# AWS WAF Demo - Cleanup Script
# This script removes all resources created by the demo
# IMPORTANT: Run this to avoid ongoing AWS charges
#

set -e

# Load network configuration
source ../config/network-config.env

echo "=========================================="
echo "Cleaning Up AWS WAF Demo Resources"
echo "=========================================="
echo ""
echo "WARNING: This will delete all demo resources!"
read -p "Are you sure? (yes/no): " confirm

if [ "$confirm" != "yes" ]; then
    echo "Cleanup cancelled."
    exit 0
fi

# Step 1: Disassociate and delete WAF
echo ""
echo "Step 1: Removing WAF..."
if [ -n "$WEB_ACL_ARN" ] && [ -n "$ALB_ARN" ]; then
    aws wafv2 disassociate-web-acl \
        --resource-arn $ALB_ARN \
        --region $REGION 2>/dev/null || echo "WAF not associated"
    
    # Delete WAF Web ACL (need to get lock token first)
    WEB_ACL_ID=$(aws wafv2 list-web-acls \
        --scope REGIONAL \
        --region $REGION \
        --query 'WebACLs[?Name==`'$WEB_ACL_NAME'`].Id' \
        --output text 2>/dev/null || echo "")
    
    if [ -n "$WEB_ACL_ID" ]; then
        LOCK_TOKEN=$(aws wafv2 get-web-acl \
            --name $WEB_ACL_NAME \
            --scope REGIONAL \
            --id $WEB_ACL_ID \
            --region $REGION \
            --query 'WebACL.LockToken' \
            --output text 2>/dev/null || echo "")
        
        if [ -n "$LOCK_TOKEN" ]; then
            aws wafv2 delete-web-acl \
                --name $WEB_ACL_NAME \
                --scope REGIONAL \
                --id $WEB_ACL_ID \
                --lock-token $LOCK_TOKEN \
                --region $REGION 2>/dev/null || echo "Web ACL already deleted"
        fi
    fi
    echo "WAF removed"
fi

# Step 2: Delete ALB
echo ""
echo "Step 2: Removing Application Load Balancer..."
if [ -n "$LISTENER_ARN" ]; then
    aws elbv2 delete-listener \
        --listener-arn $LISTENER_ARN \
        --region $REGION 2>/dev/null || echo "Listener already deleted"
fi

if [ -n "$ALB_ARN" ]; then
    aws elbv2 delete-load-balancer \
        --load-balancer-arn $ALB_ARN \
        --region $REGION 2>/dev/null || echo "ALB already deleted"
    echo "Waiting for ALB deletion..."
    sleep 30
fi

if [ -n "$TARGET_GROUP_ARN" ]; then
    aws elbv2 delete-target-group \
        --target-group-arn $TARGET_GROUP_ARN \
        --region $REGION 2>/dev/null || echo "Target Group already deleted"
fi
echo "ALB removed"

# Step 3: Terminate EC2 Instance
echo ""
echo "Step 3: Terminating EC2 Instance..."
if [ -n "$INSTANCE_ID" ]; then
    aws ec2 terminate-instances \
        --instance-ids $INSTANCE_ID \
        --region $REGION 2>/dev/null || echo "Instance already terminated"
    echo "Waiting for instance termination..."
    aws ec2 wait instance-terminated \
        --instance-ids $INSTANCE_ID \
        --region $REGION 2>/dev/null || echo "Instance terminated"
fi
echo "EC2 instance terminated"

# Step 4: Delete Security Groups
echo ""
echo "Step 4: Removing Security Groups..."
if [ -n "$EC2_SG_ID" ]; then
    aws ec2 delete-security-group \
        --group-id $EC2_SG_ID \
        --region $REGION 2>/dev/null || echo "EC2 Security Group deleted"
fi

if [ -n "$ALB_SG_ID" ]; then
    aws ec2 delete-security-group \
        --group-id $ALB_SG_ID \
        --region $REGION 2>/dev/null || echo "ALB Security Group deleted"
fi
echo "Security Groups removed"

# Step 5: Delete VPC Resources
echo ""
echo "Step 5: Removing VPC Resources..."
if [ -n "$ROUTE_TABLE_ID" ]; then
    # Get and delete all route table associations
    ASSOCIATIONS=$(aws ec2 describe-route-tables \
        --route-table-ids $ROUTE_TABLE_ID \
        --region $REGION \
        --query 'RouteTables[0].Associations[*].RouteTableAssociationId' \
        --output text 2>/dev/null || echo "")
    
    for assoc in $ASSOCIATIONS; do
        aws ec2 disassociate-route-table \
            --association-id $assoc \
            --region $REGION 2>/dev/null || echo ""
    done
    
    aws ec2 delete-route-table \
        --route-table-id $ROUTE_TABLE_ID \
        --region $REGION 2>/dev/null || echo "Route Table deleted"
fi

if [ -n "$PUBLIC_SUBNET_ID" ]; then
    aws ec2 delete-subnet \
        --subnet-id $PUBLIC_SUBNET_ID \
        --region $REGION 2>/dev/null || echo "Subnet deleted"
fi

if [ -n "$IGW_ID" ]; then
    aws ec2 detach-internet-gateway \
        --internet-gateway-id $IGW_ID \
        --vpc-id $VPC_ID \
        --region $REGION 2>/dev/null || echo ""
    
    aws ec2 delete-internet-gateway \
        --internet-gateway-id $IGW_ID \
        --region $REGION 2>/dev/null || echo "IGW deleted"
fi

if [ -n "$VPC_ID" ]; then
    aws ec2 delete-vpc \
        --vpc-id $VPC_ID \
        --region $REGION 2>/dev/null || echo "VPC deleted"
fi
echo "VPC removed"

# Step 6: Delete Key Pair
echo ""
echo "Step 6: Removing Key Pair..."
if [ -n "$KEY_NAME" ]; then
    aws ec2 delete-key-pair \
        --key-name $KEY_NAME \
        --region $REGION 2>/dev/null || echo "Key Pair deleted"
    
    rm -f ../config/$KEY_NAME.pem
fi
echo "Key Pair removed"

# Clean up config files
echo ""
echo "Removing configuration files..."
rm -f ../config/network-config.env
rm -f ../config/user-data.sh

echo ""
echo "=========================================="
echo "Cleanup Complete!"
echo "=========================================="
echo "All demo resources have been removed."
echo "Your AWS account should not incur further charges for these resources."
