#!/bin/bash
#
# AWS WAF Demo - Step 1: Setup VPC and Networking
# This script creates the VPC, subnets, and security groups needed for the demo
#

set -e

# Configuration
REGION="us-east-1"
VPC_NAME="waf-demo-vpc"
VPC_CIDR="10.0.0.0/16"
PUBLIC_SUBNET_CIDR="10.0.1.0/24"
PUBLIC_SUBNET_NAME="waf-demo-public-subnet"

echo "=========================================="
echo "Step 1: Setting up VPC and Networking"
echo "=========================================="

# Create VPC
echo "Creating VPC..."
VPC_ID=$(aws ec2 create-vpc \
    --cidr-block $VPC_CIDR \
    --region $REGION \
    --query 'Vpc.VpcId' \
    --output text)

aws ec2 create-tags \
    --resources $VPC_ID \
    --tags Key=Name,Value=$VPC_NAME Key=Project,Value=waf-demo

echo "Created VPC: $VPC_ID"

# Enable DNS support (required for ALB)
aws ec2 modify-vpc-attribute \
    --vpc-id $VPC_ID \
    --enable-dns-support

aws ec2 modify-vpc-attribute \
    --vpc-id $VPC_ID \
    --enable-dns-hostnames

echo "Enabled DNS support and hostnames"

# Create Internet Gateway
echo "Creating Internet Gateway..."
IGW_ID=$(aws ec2 create-internet-gateway \
    --region $REGION \
    --query 'InternetGateway.InternetGatewayId' \
    --output text)

aws ec2 create-tags \
    --resources $IGW_ID \
    --tags Key=Name,Value=waf-demo-igw Key=Project,Value=waf-demo

aws ec2 attach-internet-gateway \
    --vpc-id $VPC_ID \
    --internet-gateway-id $IGW_ID \
    --region $REGION

echo "Created and attached Internet Gateway: $IGW_ID"

# Create Public Subnet
echo "Creating Public Subnet..."
PUBLIC_SUBNET_ID=$(aws ec2 create-subnet \
    --vpc-id $VPC_ID \
    --cidr-block $PUBLIC_SUBNET_CIDR \
    --availability-zone ${REGION}a \
    --region $REGION \
    --query 'Subnet.SubnetId' \
    --output text)

aws ec2 create-tags \
    --resources $PUBLIC_SUBNET_ID \
    --tags Key=Name,Value=$PUBLIC_SUBNET_NAME Key=Project,Value=waf-demo

echo "Created Public Subnet: $PUBLIC_SUBNET_ID"

# Create Route Table for Public Subnet
echo "Creating Route Table..."
ROUTE_TABLE_ID=$(aws ec2 create-route-table \
    --vpc-id $VPC_ID \
    --region $REGION \
    --query 'RouteTable.RouteTableId' \
    --output text)

aws ec2 create-tags \
    --resources $ROUTE_TABLE_ID \
    --tags Key=Name,Value=waf-demo-public-rt Key=Project,Value=waf-demo

# Add route to Internet Gateway
aws ec2 create-route \
    --route-table-id $ROUTE_TABLE_ID \
    --destination-cidr-block 0.0.0.0/0 \
    --gateway-id $IGW_ID \
    --region $REGION

# Associate Route Table with Public Subnet
aws ec2 associate-route-table \
    --subnet-id $PUBLIC_SUBNET_ID \
    --route-table-id $ROUTE_TABLE_ID \
    --region $REGION

echo "Created and configured Route Table: $ROUTE_TABLE_ID"

# Create Security Group for EC2
echo "Creating Security Group for EC2..."
EC2_SG_ID=$(aws ec2 create-security-group \
    --group-name waf-demo-ec2-sg \
    --description "Security group for WAF demo EC2 instance" \
    --vpc-id $VPC_ID \
    --region $REGION \
    --query 'GroupId' \
    --output text)

# Allow HTTP from ALB (we'll update this after ALB creation)
aws ec2 authorize-security-group-ingress \
    --group-id $EC2_SG_ID \
    --protocol tcp \
    --port 80 \
    --cidr 0.0.0.0/0 \
    --region $REGION

# Allow SSH (for demo purposes - restrict in production!)
aws ec2 authorize-security-group-ingress \
    --group-id $EC2_SG_ID \
    --protocol tcp \
    --port 22 \
    --cidr 0.0.0.0/0 \
    --region $REGION

echo "Created Security Group: $EC2_SG_ID"

# Create Security Group for ALB
echo "Creating Security Group for ALB..."
ALB_SG_ID=$(aws ec2 create-security-group \
    --group-name waf-demo-alb-sg \
    --description "Security group for WAF demo ALB" \
    --vpc-id $VPC_ID \
    --region $REGION \
    --query 'GroupId' \
    --output text)

# Allow HTTP from anywhere (WAF will filter traffic)
aws ec2 authorize-security-group-ingress \
    --group-id $ALB_SG_ID \
    --protocol tcp \
    --port 80 \
    --cidr 0.0.0.0/0 \
    --region $REGION

echo "Created ALB Security Group: $ALB_SG_ID"

# Save outputs to file for other scripts
echo "Saving configuration..."
cat > ../config/network-config.env << EOF
export REGION="$REGION"
export VPC_ID="$VPC_ID"
export PUBLIC_SUBNET_ID="$PUBLIC_SUBNET_ID"
export EC2_SG_ID="$EC2_SG_ID"
export ALB_SG_ID="$ALB_SG_ID"
export IGW_ID="$IGW_ID"
export ROUTE_TABLE_ID="$ROUTE_TABLE_ID"
EOF

echo ""
echo "=========================================="
echo "VPC Setup Complete!"
echo "=========================================="
echo "VPC ID: $VPC_ID"
echo "Public Subnet ID: $PUBLIC_SUBNET_ID"
echo "EC2 Security Group ID: $EC2_SG_ID"
echo "ALB Security Group ID: $ALB_SG_ID"
echo ""
echo "Configuration saved to: config/network-config.env"
