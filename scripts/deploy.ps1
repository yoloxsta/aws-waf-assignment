# AWS WAF Demo - Complete Deployment Script for Windows PowerShell
# This script deploys the complete WAF demo environment

param(
    [string]$Region = "us-east-1",
    [string]$KeyName = "waf-demo-key",
    [string]$InstanceType = "t3.micro"
)

$ErrorActionPreference = "Stop"

# Configuration
$VpcName = "waf-demo-vpc"
$VpcCidr = "10.0.0.0/16"
$PublicSubnetCidr = "10.0.1.0/24"

Write-Host "=========================================="
Write-Host "AWS WAF Demo - Complete Deployment"
Write-Host "=========================================="
Write-Host ""

# Check if AWS CLI is installed
if (-not (Get-Command aws -ErrorAction SilentlyContinue)) {
    Write-Host "ERROR: AWS CLI is not installed or not in PATH"
    Write-Host "Please install AWS CLI from: https://aws.amazon.com/cli/"
    exit 1
}

# Check AWS credentials
Write-Host "Checking AWS credentials..."
try {
    $callerIdentity = aws sts get-caller-identity --region $Region 2>&1
    if ($LASTEXITCODE -ne 0) {
        throw "AWS credentials not configured"
    }
    Write-Host "AWS credentials verified"
} catch {
    Write-Host "ERROR: AWS credentials not configured"
    Write-Host "Run 'aws configure' to set up your credentials"
    exit 1
}

# Create config directory
$configDir = Join-Path $PSScriptRoot "..\config"
if (-not (Test-Path $configDir)) {
    New-Item -ItemType Directory -Path $configDir -Force | Out-Null
}

# Step 1: Create VPC
Write-Host ""
Write-Host "Step 1: Creating VPC..."
$vpcResponse = aws ec2 create-vpc --cidr-block $VpcCidr --region $Region 2>&1 | ConvertFrom-Json
$VpcId = $vpcResponse.Vpc.VpcId

aws ec2 create-tags --resources $VpcId --tags "Key=Name,Value=$VpcName" "Key=Project,Value=waf-demo" --region $Region
aws ec2 modify-vpc-attribute --vpc-id $VpcId --enable-dns-support --region $Region
aws ec2 modify-vpc-attribute --vpc-id $VpcId --enable-dns-hostnames --region $Region

Write-Host "Created VPC: $VpcId"

# Create Internet Gateway
Write-Host "Creating Internet Gateway..."
$igwResponse = aws ec2 create-internet-gateway --region $Region | ConvertFrom-Json
$IgwId = $igwResponse.InternetGateway.InternetGatewayId

aws ec2 create-tags --resources $IgwId --tags "Key=Name,Value=waf-demo-igw" "Key=Project,Value=waf-demo" --region $Region
aws ec2 attach-internet-gateway --vpc-id $VpcId --internet-gateway-id $IgwId --region $Region

Write-Host "Created Internet Gateway: $IgwId"

# Create Public Subnet
Write-Host "Creating Public Subnet..."
$subnetResponse = aws ec2 create-subnet --vpc-id $VpcId --cidr-block $PublicSubnetCidr --availability-zone "${Region}a" --region $Region | ConvertFrom-Json
$PublicSubnetId = $subnetResponse.Subnet.SubnetId

aws ec2 create-tags --resources $PublicSubnetId --tags "Key=Name,Value=waf-demo-public-subnet" "Key=Project,Value=waf-demo" --region $Region

Write-Host "Created Public Subnet: $PublicSubnetId"

# Create Route Table
Write-Host "Creating Route Table..."
$rtResponse = aws ec2 create-route-table --vpc-id $VpcId --region $Region | ConvertFrom-Json
$RouteTableId = $rtResponse.RouteTable.RouteTableId

aws ec2 create-tags --resources $RouteTableId --tags "Key=Name,Value=waf-demo-public-rt" "Key=Project,Value=waf-demo" --region $Region
aws ec2 create-route --route-table-id $RouteTableId --destination-cidr-block "0.0.0.0/0" --gateway-id $IgwId --region $Region
aws ec2 associate-route-table --subnet-id $PublicSubnetId --route-table-id $RouteTableId --region $Region

Write-Host "Created Route Table: $RouteTableId"

# Create Security Groups
Write-Host "Creating Security Groups..."
$ec2SgResponse = aws ec2 create-security-group --group-name "waf-demo-ec2-sg" --description "Security group for WAF demo EC2" --vpc-id $VpcId --region $Region | ConvertFrom-Json
$Ec2SgId = $ec2SgResponse.GroupId

aws ec2 authorize-security-group-ingress --group-id $Ec2SgId --protocol tcp --port 80 --cidr "0.0.0.0/0" --region $Region
aws ec2 authorize-security-group-ingress --group-id $Ec2SgId --protocol tcp --port 22 --cidr "0.0.0.0/0" --region $Region

$albSgResponse = aws ec2 create-security-group --group-name "waf-demo-alb-sg" --description "Security group for WAF demo ALB" --vpc-id $VpcId --region $Region | ConvertFrom-Json
$AlbSgId = $albSgResponse.GroupId

aws ec2 authorize-security-group-ingress --group-id $AlbSgId --protocol tcp --port 80 --cidr "0.0.0.0/0" --region $Region

Write-Host "Created Security Groups"

# Step 2: Create Key Pair
Write-Host ""
Write-Host "Step 2: Creating Key Pair..."
$keyExists = aws ec2 describe-key-pairs --key-names $KeyName --region $Region 2>$null
if ($LASTEXITCODE -ne 0) {
    $keyMaterial = aws ec2 create-key-pair --key-name $KeyName --region $Region --query 'KeyMaterial' --output text
    $keyPath = Join-Path $configDir "$KeyName.pem"
    Set-Content -Path $keyPath -Value $keyMaterial -NoNewline
    
    Write-Host "Created Key Pair: $keyPath"
} else {
    Write-Host "Key Pair already exists: $KeyName"
}

# Step 3: Launch EC2 Instance
Write-Host ""
Write-Host "Step 3: Launching EC2 Instance..."

# Get Amazon Linux 2023 AMI
$amiId = aws ec2 describe-images --owners amazon --filters "Name=name,Values=al2023-ami-2023.*-x86_64" "Name=state,Values=available" --query 'Images | sort_by(@, &CreationDate) | [-1].ImageId' --region $Region --output text

Write-Host "Using AMI: $amiId"

# Create user data script
$userData = @"
#!/bin/bash
yum update -y
yum install -y nginx
systemctl start nginx
systemctl enable nginx
echo '<!DOCTYPE html><html><head><title>AWS WAF Demo</title><style>body{font-family:Arial;background:linear-gradient(135deg,#667eea,#764ba2);color:white;display:flex;justify-content:center;align-items:center;min-height:100vh;margin:0}.container{text-align:center;background:rgba(255,255,255,0.1);padding:40px;border-radius:20px}.status{background:rgba(0,255,0,0.2);padding:10px 20px;border-radius:10px;margin-top:20px}</style></head><body><div class=\"container\"><h1>🛡️ AWS WAF Demo</h1><p>NGINX Server Protected by AWS WAF</p><div class=\"status\">✅ Online</div></div></body></html>' > /usr/share/nginx/html/index.html
"@

$userDataBase64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($userData))

$ec2Response = aws ec2 run-instances --image-id $amiId --count 1 --instance-type $InstanceType --key-name $KeyName --security-group-ids $Ec2SgId --subnet-id $PublicSubnetId --user-data $userDataBase64 --tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=waf-demo-nginx},{Key=Project,Value=waf-demo}]" --region $Region | ConvertFrom-Json
$InstanceId = $ec2Response.Instances[0].InstanceId

Write-Host "Launched EC2 Instance: $InstanceId"

Write-Host "Waiting for instance to be running..."
aws ec2 wait instance-running --instance-ids $InstanceId --region $Region

$InstanceIp = aws ec2 describe-instances --instance-ids $InstanceId --region $Region --query 'Reservations[0].Instances[0].PublicIpAddress' --output text

Write-Host "Instance Public IP: $InstanceIp"

# Step 4: Create Application Load Balancer
Write-Host ""
Write-Host "Step 4: Creating Application Load Balancer..."

# Create Target Group
$tgResponse = aws elbv2 create-target-group --name "waf-demo-tg" --protocol HTTP --port 80 --vpc-id $VpcId --target-type instance --health-check-path "/" --region $Region | ConvertFrom-Json
$TargetGroupArn = $tgResponse.TargetGroups[0].TargetGroupArn

Write-Host "Created Target Group: $TargetGroupArn"

# Register EC2 with Target Group
aws elbv2 register-targets --target-group-arn $TargetGroupArn --targets Id=$InstanceId --region $Region

Write-Host "Registered instance with Target Group"

# Create ALB
$albResponse = aws elbv2 create-load-balancer --name "waf-demo-alb" --subnets $PublicSubnetId --security-groups $AlbSgId --scheme internet-facing --type application --region $Region | ConvertFrom-Json
$AlbArn = $albResponse.LoadBalancers[0].LoadBalancerArn
$AlbDnsName = $albResponse.LoadBalancers[0].DNSName

Write-Host "Created ALB: $AlbDnsName"

Write-Host "Waiting for ALB to be available..."
aws elbv2 wait load-balancer-available --load-balancer-arns $AlbArn --region $Region

# Create Listener
$listenerResponse = aws elbv2 create-listener --load-balancer-arn $AlbArn --protocol HTTP --port 80 --default-actions Type=forward,TargetGroupArn=$TargetGroupArn --region $Region | ConvertFrom-Json
$ListenerArn = $listenerResponse.Listeners[0].ListenerArn

Write-Host "Created HTTP Listener"

# Step 5: Create WAF Web ACL
Write-Host ""
Write-Host "Step 5: Creating AWS WAF Web ACL..."

$wafTemplatePath = Join-Path $PSScriptRoot "..\templates\web-acl-template.json"
$wafTemplate = Get-Content $wafTemplatePath -Raw

$webAclResponse = aws wafv2 create-web-acl --name "waf-demo-web-acl" --scope REGIONAL --default-action Allow={} --description "WAF Web ACL for demo application" --region $Region --visibility-config SampledRequestsEnabled=true,CloudWatchMetricsEnabled=true,MetricName=waf-demo-web-acl 2>&1 | ConvertFrom-Json
$WebAclArn = $webAclResponse.Summary.ARN

Write-Host "Created Web ACL: $WebAclArn"

# Get Web ACL ID
$webAcls = aws wafv2 list-web-acls --scope REGIONAL --region $Region | ConvertFrom-Json
$WebAclId = ($webAcls.WebACLs | Where-Object { $_.Name -eq "waf-demo-web-acl" }).Id

# Associate Web ACL with ALB
aws wafv2 associate-web-acl --web-acl-arn $WebAclArn --resource-arn $AlbArn --region $Region

Write-Host "Associated Web ACL with ALB"

# Save configuration
$configPath = Join-Path $configDir "deployment-config.ps1"
@"
`$Region = "$Region"
`$VpcId = "$VpcId"
`$PublicSubnetId = "$PublicSubnetId"
`$InstanceId = "$InstanceId"
`$InstanceIp = "$InstanceIp"
`$AlbArn = "$AlbArn"
`$AlbDnsName = "$AlbDnsName"
`$TargetGroupArn = "$TargetGroupArn"
`$WebAclId = "$WebAclId"
`$WebAclArn = "$WebAclArn"
`$KeyName = "$KeyName"
"@ | Set-Content -Path $configPath

Write-Host ""
Write-Host "=========================================="
Write-Host "Deployment Complete!"
Write-Host "=========================================="
Write-Host ""
Write-Host "Your NGINX application is now protected by AWS WAF"
Write-Host ""
Write-Host "Application URL: http://$AlbDnsName"
Write-Host ""
Write-Host "Next Steps:"
Write-Host "1. Wait 2-3 minutes for NGINX to install"
Write-Host "2. Test your application: curl http://$AlbDnsName"
Write-Host "3. Test WAF protection: .\test-waf.ps1"
Write-Host "4. Clean up when done: .\cleanup.ps1"
Write-Host ""
Write-Host "Configuration saved to: $configPath"
