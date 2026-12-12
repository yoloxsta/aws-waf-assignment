#!/bin/bash
#
# AWS WAF Demo - Step 2: Launch EC2 Instance with NGINX
# This script creates an EC2 instance and installs NGINX web server
#

set -e

# Load network configuration
source ../config/network-config.env

# Configuration
INSTANCE_NAME="waf-demo-nginx"
INSTANCE_TYPE="t3.micro"
KEY_NAME="waf-demo-key"

echo "=========================================="
echo "Step 2: Setting up EC2 with NGINX"
echo "=========================================="

# Check if key pair exists, create if not
echo "Checking for existing key pair..."
if ! aws ec2 describe-key-pairs --key-names $KEY_NAME --region $REGION 2>/dev/null; then
    echo "Creating new key pair..."
    aws ec2 create-key-pair \
        --key-name $KEY_NAME \
        --region $REGION \
        --query 'KeyMaterial' \
        --output text > ../config/$KEY_NAME.pem
    
    chmod 400 ../config/$KEY_NAME.pem
    echo "Key pair created: ../config/$KEY_NAME.pem"
else
    echo "Key pair already exists: $KEY_NAME"
fi

# Get latest Amazon Linux 2023 AMI
echo "Finding latest Amazon Linux 2023 AMI..."
AMI_ID=$(aws ec2 describe-images \
    --owners amazon \
    --filters "Name=name,Values=al2023-ami-2023.*-x86_64" "Name=state,Values=available" \
    --query 'Images | sort_by(@, &CreationDate) | [-1].ImageId' \
    --region $REGION \
    --output text)

echo "Using AMI: $AMI_ID"

# Create user data script for NGINX installation
cat > ../config/user-data.sh << 'USERDATA'
#!/bin/bash
# Update system
yum update -y

# Install NGINX
yum install -y nginx

# Create custom web page
cat > /usr/share/nginx/html/index.html << 'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>AWS WAF Demo - NGINX</title>
    <style>
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
            margin: 0;
        }
        .container {
            text-align: center;
            background: rgba(255, 255, 255, 0.1);
            padding: 40px;
            border-radius: 20px;
            backdrop-filter: blur(10px);
            box-shadow: 0 8px 32px rgba(0, 0, 0, 0.1);
        }
        h1 { font-size: 3em; margin-bottom: 20px; }
        p { font-size: 1.2em; opacity: 0.9; }
        .logo { font-size: 5em; margin-bottom: 20px; }
        .status {
            background: rgba(0, 255, 0, 0.2);
            padding: 10px 20px;
            border-radius: 10px;
            margin-top: 20px;
            display: inline-block;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="logo">🛡️</div>
        <h1>AWS WAF Demo</h1>
        <p>NGINX Web Server Running Successfully</p>
        <div class="status">✅ Protected by AWS WAF</div>
    </div>
</body>
</html>
EOF

# Start and enable NGINX
systemctl start nginx
systemctl enable nginx

# Log completion
echo "NGINX installation completed at $(date)" >> /var/log/user-data.log
USERDATA

# Launch EC2 Instance
echo "Launching EC2 instance..."
INSTANCE_ID=$(aws ec2 run-instances \
    --image-id $AMI_ID \
    --count 1 \
    --instance-type $INSTANCE_TYPE \
    --key-name $KEY_NAME \
    --security-group-ids $EC2_SG_ID \
    --subnet-id $PUBLIC_SUBNET_ID \
    --user-data file://../config/user-data.sh \
    --tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=$INSTANCE_NAME},{Key=Project,Value=waf-demo}]" \
    --region $REGION \
    --query 'Instances[0].InstanceId' \
    --output text)

echo "Created EC2 Instance: $INSTANCE_ID"

# Wait for instance to be running
echo "Waiting for instance to be running..."
aws ec2 wait instance-running \
    --instance-ids $INSTANCE_ID \
    --region $REGION

# Get instance public IP
PUBLIC_IP=$(aws ec2 describe-instances \
    --instance-ids $INSTANCE_ID \
    --region $REGION \
    --query 'Reservations[0].Instances[0].PublicIpAddress' \
    --output text)

# Save outputs
cat >> ../config/network-config.env << EOF
export INSTANCE_ID="$INSTANCE_ID"
export INSTANCE_PUBLIC_IP="$PUBLIC_IP"
export KEY_NAME="$KEY_NAME"
EOF

echo ""
echo "=========================================="
echo "EC2 Setup Complete!"
echo "=========================================="
echo "Instance ID: $INSTANCE_ID"
echo "Public IP: $PUBLIC_IP"
echo ""
echo "Wait 2-3 minutes for NGINX to install via user data script."
echo "Then test: curl http://$PUBLIC_IP"
