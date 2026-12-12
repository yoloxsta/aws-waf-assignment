#!/bin/bash
#
# AWS WAF Demo - Step 3: Setup Application Load Balancer
# This script creates an ALB that will be protected by WAF
#

set -e

# Load network configuration
source ../config/network-config.env

# Configuration
ALB_NAME="waf-demo-alb"
TARGET_GROUP_NAME="waf-demo-tg"

echo "=========================================="
echo "Step 3: Setting up Application Load Balancer"
echo "=========================================="

# Create Target Group
echo "Creating Target Group..."
TARGET_GROUP_ARN=$(aws elbv2 create-target-group \
    --name $TARGET_GROUP_NAME \
    --protocol HTTP \
    --port 80 \
    --vpc-id $VPC_ID \
    --target-type instance \
    --health-check-path "/" \
    --health-check-interval-seconds 30 \
    --health-check-timeout-seconds 5 \
    --healthy-threshold-count 2 \
    --unhealthy-threshold-count 3 \
    --region $REGION \
    --query 'TargetGroups[0].TargetGroupArn' \
    --output text)

echo "Created Target Group: $TARGET_GROUP_ARN"

# Register EC2 instance with Target Group
echo "Registering EC2 instance with Target Group..."
aws elbv2 register-targets \
    --target-group-arn $TARGET_GROUP_ARN \
    --targets Id=$INSTANCE_ID \
    --region $REGION

echo "Registered instance: $INSTANCE_ID"

# Create Application Load Balancer
echo "Creating Application Load Balancer..."
ALB_ARN=$(aws elbv2 create-load-balancer \
    --name $ALB_NAME \
    --subnets $PUBLIC_SUBNET_ID \
    --security-groups $ALB_SG_ID \
    --scheme internet-facing \
    --type application \
    --ip-address-type ipv4 \
    --region $REGION \
    --query 'LoadBalancers[0].LoadBalancerArn' \
    --output text)

echo "Created ALB: $ALB_ARN"

# Wait for ALB to be available
echo "Waiting for ALB to be available..."
aws elbv2 wait load-balancer-available \
    --load-balancer-arns $ALB_ARN \
    --region $REGION

# Create Listener
echo "Creating HTTP Listener..."
LISTENER_ARN=$(aws elbv2 create-listener \
    --load-balancer-arn $ALB_ARN \
    --protocol HTTP \
    --port 80 \
    --default-actions Type=forward,TargetGroupArn=$TARGET_GROUP_ARN \
    --region $REGION \
    --query 'Listeners[0].ListenerArn' \
    --output text)

echo "Created Listener: $LISTENER_ARN"

# Get ALB DNS Name
ALB_DNS_NAME=$(aws elbv2 describe-load-balancers \
    --load-balancer-arns $ALB_ARN \
    --region $REGION \
    --query 'LoadBalancers[0].DNSName' \
    --output text)

# Save outputs
cat >> ../config/network-config.env << EOF
export ALB_ARN="$ALB_ARN"
export ALB_DNS_NAME="$ALB_DNS_NAME"
export TARGET_GROUP_ARN="$TARGET_GROUP_ARN"
export LISTENER_ARN="$LISTENER_ARN"
EOF

echo ""
echo "=========================================="
echo "ALB Setup Complete!"
echo "=========================================="
echo "ALB DNS Name: $ALB_DNS_NAME"
echo "Target Group ARN: $TARGET_GROUP_ARN"
echo ""
echo "Test your application: curl http://$ALB_DNS_NAME"
