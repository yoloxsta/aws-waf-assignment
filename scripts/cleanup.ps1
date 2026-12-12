# AWS WAF Demo - Cleanup Script (PowerShell)
# This script removes all resources created by the demo
# IMPORTANT: Run this to avoid ongoing AWS charges

param(
    [string]$ConfigPath = "..\config\deployment-config.ps1"
)

$ErrorActionPreference = "Continue"

# Load configuration
$configFile = Join-Path $PSScriptRoot $ConfigPath
if (-not (Test-Path $configFile)) {
    Write-Host "ERROR: Configuration file not found: $configFile"
    Write-Host "Resources may have already been cleaned up or deployment failed."
    exit 1
}

. $configFile

Write-Host "=========================================="
Write-Host "Cleaning Up AWS WAF Demo Resources"
Write-Host "=========================================="
Write-Host ""
Write-Host "WARNING: This will delete all demo resources!"
$confirm = Read-Host "Are you sure? (yes/no)"

if ($confirm -ne "yes") {
    Write-Host "Cleanup cancelled."
    exit 0
}

# Step 1: Disassociate and delete WAF
Write-Host ""
Write-Host "Step 1: Removing WAF..."
if ($WebAclArn -and $AlbArn) {
    aws wafv2 disassociate-web-acl --resource-arn $AlbArn --region $Region 2>$null
    
    if ($WebAclId) {
        $webAcl = aws wafv2 get-web-acl --name "waf-demo-web-acl" --scope REGIONAL --id $WebAclId --region $Region 2>$null | ConvertFrom-Json
        if ($webAcl) {
            $lockToken = $webAcl.WebACL.LockToken
            aws wafv2 delete-web-acl --name "waf-demo-web-acl" --scope REGIONAL --id $WebAclId --lock-token $lockToken --region $Region 2>$null
        }
    }
    Write-Host "WAF removed"
}

# Step 2: Delete ALB
Write-Host ""
Write-Host "Step 2: Removing Application Load Balancer..."
if ($ListenerArn) {
    aws elbv2 delete-listener --listener-arn $ListenerArn --region $Region 2>$null
}

if ($AlbArn) {
    aws elbv2 delete-load-balancer --load-balancer-arn $AlbArn --region $Region 2>$null
    Write-Host "Waiting for ALB deletion..."
    Start-Sleep -Seconds 30
}

if ($TargetGroupArn) {
    aws elbv2 delete-target-group --target-group-arn $TargetGroupArn --region $Region 2>$null
}
Write-Host "ALB removed"

# Step 3: Terminate EC2 Instance
Write-Host ""
Write-Host "Step 3: Terminating EC2 Instance..."
if ($InstanceId) {
    aws ec2 terminate-instances --instance-ids $InstanceId --region $Region 2>$null
    Write-Host "Waiting for instance termination..."
    aws ec2 wait instance-terminated --instance-ids $InstanceId --region $Region 2>$null
}
Write-Host "EC2 instance terminated"

# Step 4: Delete Security Groups
Write-Host ""
Write-Host "Step 4: Removing Security Groups..."
Start-Sleep -Seconds 10  # Wait for resources to release

# Get Security Group IDs from VPC
$sgs = aws ec2 describe-security-groups --filters "Name=vpc-id,Values=$VpcId" "Name=group-name,Values=waf-demo-*-sg" --region $Region 2>$null | ConvertFrom-Json
foreach ($sg in $sgs.SecurityGroups) {
    aws ec2 delete-security-group --group-id $sg.GroupId --region $Region 2>$null
}
Write-Host "Security Groups removed"

# Step 5: Delete VPC Resources
Write-Host ""
Write-Host "Step 5: Removing VPC Resources..."

# Delete Route Table Associations
if ($RouteTableId) {
    $rt = aws ec2 describe-route-tables --route-table-ids $RouteTableId --region $Region 2>$null | ConvertFrom-Json
    if ($rt -and $rt.RouteTables[0].Associations) {
        foreach ($assoc in $rt.RouteTables[0].Associations) {
            aws ec2 disassociate-route-table --association-id $assoc.RouteTableAssociationId --region $Region 2>$null
        }
    }
    aws ec2 delete-route-table --route-table-id $RouteTableId --region $Region 2>$null
}

# Delete Subnets
$subnets = aws ec2 describe-subnets --filters "Name=vpc-id,Values=$VpcId" "Name=tag:Project,Values=waf-demo" --region $Region 2>$null | ConvertFrom-Json
foreach ($subnet in $subnets.Subnets) {
    aws ec2 delete-subnet --subnet-id $subnet.SubnetId --region $Region 2>$null
}

# Detach and Delete Internet Gateway
if ($IgwId) {
    aws ec2 detach-internet-gateway --internet-gateway-id $IgwId --vpc-id $VpcId --region $Region 2>$null
    aws ec2 delete-internet-gateway --internet-gateway-id $IgwId --region $Region 2>$null
}

# Delete VPC
if ($VpcId) {
    aws ec2 delete-vpc --vpc-id $VpcId --region $Region 2>$null
}
Write-Host "VPC removed"

# Step 6: Delete Key Pair
Write-Host ""
Write-Host "Step 6: Removing Key Pair..."
if ($KeyName) {
    aws ec2 delete-key-pair --key-name $KeyName --region $Region 2>$null
    
    $keyPath = Join-Path $PSScriptRoot "..\config\$KeyName.pem"
    if (Test-Path $keyPath) {
        Remove-Item $keyPath -Force
    }
}
Write-Host "Key Pair removed"

# Clean up config files
Write-Host ""
Write-Host "Removing configuration files..."
$configDir = Join-Path $PSScriptRoot "..\config"
if (Test-Path $configDir) {
    Remove-Item $configDir -Recurse -Force 2>$null
}

Write-Host ""
Write-Host "=========================================="
Write-Host "Cleanup Complete!"
Write-Host "=========================================="
Write-Host "All demo resources have been removed."
Write-Host "Your AWS account should not incur further charges for these resources."
