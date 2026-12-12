# AWS WAF Learning Lab - Console Step-by-Step Guide

Complete hands-on lab to learn AWS WAF using the AWS Management Console. Deploy NGINX on EC2 and protect it with WAF.

---

## Table of Contents

1. [What is AWS WAF?](#what-is-aws-waf)
2. [Why Use AWS WAF?](#why-use-aws-waf)
3. [Architecture Overview](#architecture-overview)
4. [Lab Setup - Step by Step](#lab-setup)
5. [Testing WAF Protection](#testing-waf)
6. [Monitoring and Logs](#monitoring)
7. [Clean Up Resources](#cleanup)

---

## What is AWS WAF?

**AWS WAF (Web Application Firewall)** is a managed service that protects your web applications from common attacks at Layer 7 (Application Layer).

### What It Protects Against

| Attack Type | Description | Example |
|-------------|-------------|---------|
| **SQL Injection** | Malicious SQL code in requests | `' OR '1'='1` |
| **Cross-Site Scripting (XSS)** | Injected scripts in web pages | `<script>alert(1)</script>` |
| **DDoS Attacks** | Overwhelming traffic floods | HTTP flood attacks |
| **Bot Traffic** | Automated malicious requests | Credential stuffing |
| **Path Traversal** | Accessing unauthorized files | `../../../etc/passwd` |

### Core Components

```
┌─────────────────────────────────────────────────────────────┐
│                        Web ACL                               │
│  (Web Access Control List - Main container for rules)       │
│                                                              │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │    Rules     │  │  Rule Groups │  │   IP Sets    │      │
│  │ (Conditions) │  │ (Collections) │  │ (IP Lists)   │      │
│  └──────────────┘  └──────────────┘  └──────────────┘      │
└─────────────────────────────────────────────────────────────┘
```

---

## Why Use AWS WAF?

### Benefits

| ✅ | Benefit | Description |
|---|---------|-------------|
| 1 | **Protection** | OWASP Top 10 vulnerability defense |
| 2 | **Visibility** | CloudWatch metrics and detailed logging |
| 3 | **Bot Control** | Managed bot detection and mitigation |
| 4 | **Geo Blocking** | Block or allow by country |
| 5 | **Rate Limiting** | Throttle requests per IP |
| 6 | **Cost Effective** | Pay only for what you use (~$10/month) |

---

## Architecture Overview

### What We'll Build

```
    INTERNET
        │
        ▼
┌───────────────────┐
│    AWS WAF        │  ◄── Web ACL with rules
│  (Web ACL)        │
└───────────────────┘
        │
        ▼
┌───────────────────┐
│ Application Load  │  ◄── Distributes traffic
│    Balancer       │
└───────────────────┘
        │
        ▼
┌───────────────────┐
│   EC2 Instance    │  ◄── NGINX web server
│   (NGINX)         │
└───────────────────┘
```

### Flow

1. User sends HTTP request
2. WAF inspects and filters malicious traffic
3. Clean traffic reaches your application
4. Attacks get blocked (HTTP 403)

---

## Lab Setup - Step by Step

### Prerequisites

Before starting this lab, you need:

| Requirement | Description |
|-------------|-------------|
| ✅ **AWS Account** | Create one at https://aws.amazon.com/free/ |
| ✅ **AWS Credentials** | Your AWS account login (email + password) or IAM user credentials |
| ✅ **Browser** | Chrome, Firefox, Edge, or Safari |
| ✅ **Region** | **us-east-1** (N. Virginia) recommended |

### How to Access AWS Console

1. **Open your browser** and go to: https://console.aws.amazon.com/
2. **Sign in** with your AWS account:
   - **Root user**: Enter your email address and password
   - **IAM user**: Enter your account ID or alias, then username and password
3. **Verify your region**: Check the top-right corner shows **N. Virginia** or **us-east-1**
   - If not, click the region dropdown and select **US East (N. Virginia) us-east-1**

> ⚠️ **Note:** This lab uses **your own AWS account**. You'll log in with your credentials through the browser. No credentials are stored or shared in this guide.

### Cost Warning

This lab creates resources that may incur charges:
- **Free Tier eligible**: EC2 (t2.micro/t3.micro), some WAF usage
- **Paid resources**: ALB (~$16/month), WAF (~$10/month)
- **Always clean up** when done to avoid ongoing charges

---

## Step 1: Create VPC

**Goal:** Create a network for your EC2 instance.

### 1.1 Navigate to VPC

1. Open AWS Console: https://console.aws.amazon.com/
2. In the search bar, type **VPC** and click it
3. Make sure you're in **us-east-1** (check top right corner)

### 1.2 Create VPC

1. Click **Create VPC** button (orange button)
2. Choose **VPC and more** (recommended - creates everything together)
3. Fill in the form:

| Field | Value |
|-------|-------|
| Name tag auto-generation | `waf-demo` |
| Number of Availability Zones | 1 |
| Number of public subnets | 1 |
| Number of private subnets | 0 |
| NAT gateways | None |
| VPC endpoints | None |

4. Click **Create VPC**
5. Wait for creation to complete (green success message)

### 1.3 Verify Resources Created

You should see:
- ✅ VPC: `waf-demo-vpc`
- ✅ Public Subnet: `waf-demo-public-subnet-1`
- ✅ Internet Gateway: `waf-demo-igw`
- ✅ Route Table: `waf-demo-public-rt`

---

## Step 2: Create Security Groups

**Goal:** Create firewall rules for EC2 and ALB.

### 2.1 Create EC2 Security Group

1. In VPC console, go to **Security** → **Security Groups**
2. Click **Create security group**

| Field | Value |
|-------|-------|
| Security group name | `waf-demo-ec2-sg` |
| Description | `Security group for EC2 instance` |
| VPC | Select `waf-demo-vpc` |

3. Add Inbound Rules:

| Type | Protocol | Port | Source | Description |
|------|----------|------|--------|-------------|
| HTTP | TCP | 80 | 0.0.0.0/0 | Allow HTTP |
| SSH | TCP | 22 | 0.0.0.0/0 | Allow SSH |

4. Click **Create security group**

### 2.2 Create ALB Security Group

1. Click **Create security group** again

| Field | Value |
|-------|-------|
| Security group name | `waf-demo-alb-sg` |
| Description | `Security group for ALB` |
| VPC | Select `waf-demo-vpc` |

2. Add Inbound Rule:

| Type | Protocol | Port | Source |
|------|----------|------|--------|
| HTTP | TCP | 80 | 0.0.0.0/0 |

3. Click **Create security group**

---

## Step 3: Launch EC2 Instance with NGINX

**Goal:** Create a web server running NGINX.

### 3.1 Navigate to EC2

1. In AWS Console search, type **EC2** and click it
2. Click **Launch Instance** (orange button)

### 3.2 Configure Instance

**Step 1: Name and tags**
- Name: `waf-demo-nginx`

**Step 2: Choose AMI**
- Select: **Amazon Linux 2023 AMI** (Free Tier eligible)

**Step 3: Choose Instance Type**
- Select: **t2.micro** or **t3.micro** (Free Tier eligible)

**Step 4: Key Pair**
- Click **Create new key pair**
- Name: `waf-demo-key`
- Type: RSA
- Format: .pem
- Click **Create key pair**
- ⚠️ Save the downloaded `.pem` file! You'll need it for SSH

**Step 5: Network settings**
- VPC: Select `waf-demo-vpc`
- Subnet: Select `waf-demo-public-subnet-1`
- Auto-assign public IP: **Enable**
- Security group: **Select existing** → `waf-demo-ec2-sg`

**Step 6: User Data (IMPORTANT!)**
- Click **Advanced details** to expand
- Scroll to **User data**
- Paste this script:

```bash
#!/bin/bash
yum update -y
yum install -y nginx
systemctl start nginx
systemctl enable nginx

# Create a demo web page
cat > /usr/share/nginx/html/index.html << 'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>AWS WAF Demo</title>
    <style>
        body {
            font-family: Arial, sans-serif;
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
        }
        h1 { font-size: 3em; margin-bottom: 10px; }
        .status {
            background: rgba(0, 255, 0, 0.2);
            padding: 15px 30px;
            border-radius: 10px;
            margin-top: 20px;
            display: inline-block;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>🛡️ AWS WAF Demo</h1>
        <p>NGINX Web Server Running</p>
        <div class="status">✅ Protected by AWS WAF</div>
        <p style="margin-top: 30px; opacity: 0.8;">
            Instance ID: $(hostname)<br>
            Time: $(date)
        </p>
    </div>
</body>
</html>
EOF

echo "NGINX installation completed" >> /var/log/user-data.log
```

### 3.3 Launch Instance

1. Click **Launch Instance**
2. Wait for instance state to become **Running** (2-3 minutes)
3. Click the instance ID to view details
4. **Copy the Public IPv4 address** - you'll need it later

### 3.4 Verify NGINX is Running

1. Open a new browser tab
2. Go to: `http://YOUR-EC2-PUBLIC-IP`
3. You should see the AWS WAF Demo page

✅ **Checkpoint:** Your NGINX server is running and accessible!

---

## Step 4: Create Application Load Balancer

**Goal:** Create an ALB to distribute traffic (WAF attaches to ALB, not directly to EC2).

### 4.1 Create Target Group

1. In EC2 console, go to **Load Balancing** → **Target Groups**
2. Click **Create target group**

| Field | Value |
|-------|-------|
| Choose a target type | **Instances** |
| Target group name | `waf-demo-tg` |
| Protocol | HTTP |
| Port | 80 |
| VPC | `waf-demo-vpc` |
| Health check path | `/` |

3. Click **Next**
4. Select your EC2 instance (`waf-demo-nginx`)
5. Click **Include as pending below**
6. Click **Create target group**

### 4.2 Create Load Balancer

1. Go to **Load Balancing** → **Load Balancers**
2. Click **Create Load Balancer**
3. Under **Application Load Balancer**, click **Create**

**Basic Configuration:**
| Field | Value |
|-------|-------|
| Load balancer name | `waf-demo-alb` |
| Scheme | **Internet-facing** |
| IP address type | IPv4 |

**Network Mapping:**
| Field | Value |
|-------|-------|
| VPC | `waf-demo-vpc` |
| Mappings | Select `us-east-1a` and choose `waf-demo-public-subnet-1` |

**Security Groups:**
- Remove default security group
- Select `waf-demo-alb-sg`

**Listeners:**
| Protocol | Port | Default action |
|----------|------|----------------|
| HTTP | 80 | Forward to `waf-demo-tg` |

4. Click **Create Load Balancer**
5. Wait for state to become **Active** (2-5 minutes)

### 4.3 Get ALB DNS Name

1. Select your load balancer
2. Copy the **DNS name** (e.g., `waf-demo-alb-123456.us-east-1.elb.amazonaws.com`)

### 4.4 Test ALB

1. Open browser: `http://YOUR-ALB-DNS-NAME`
2. You should see the demo page again

✅ **Checkpoint:** Your ALB is working and forwarding traffic to EC2!

---

## Step 5: Create AWS WAF Web ACL

**Goal:** Create a Web ACL and attach it to the ALB.

### 5.1 Navigate to WAF

1. In AWS Console search, type **WAF** and click **WAF & Shield**
2. If prompted, click **Go to AWS WAF**
3. Make sure you're in **us-east-1**

### 5.2 Create Web ACL

1. Click **Create web ACL**

**Step 1: Name and description**
| Field | Value |
|-------|-------|
| Name | `waf-demo-web-acl` |
| Description | `Web ACL for WAF demo` |
| CloudWatch metric name | `waf-demo-web-acl` (auto-filled) |
| Resource type | **Regional resources** (for ALB) |
| Region | **US East (N. Virginia)** |

2. Click **Next**

### 5.3 Add Managed Rules

**Step 2: Add rules and rule groups**

1. Click **Add managed rule groups**

2. **Add AWS managed rule groups:**

Click on each rule group below to expand, then click **Add to web ACL**:

| Rule Group | Protection | Action |
|------------|------------|--------|
| **AWSManagedRulesCommonRuleSet** | OWASP Top 10 | Click Add |
| **AWSManagedRulesSQLiRuleSet** | SQL Injection | Click Add |
| **AWSManagedRulesXSSRuleSet** | Cross-Site Scripting | Click Add |

3. You should see these rules listed under "Rules to add to web ACL"

4. Click **Next**

### 5.4 Set Priority

**Step 3: Set rule priority**

The rules should already be in priority order:
1. AWS-AWSManagedRulesCommonRuleSet (Priority 1)
2. AWS-AWSManagedRulesSQLiRuleSet (Priority 2)
3. AWS-AWSManagedRulesXSSRuleSet (Priority 3)

5. Click **Next**

### 5.5 Configure Default Action

**Step 4: Configure default web ACL action**

- Default action: **Allow** (allow traffic that doesn't match any rules)

6. Click **Next**

### 5.6 Associate with ALB

**Step 5: Associate AWS resources**

1. Under **Regional resources**, click **Add AWS resources**
2. Select your Application Load Balancer: `waf-demo-alb`
3. Click **Add**
4. Click **Next**

### 5.7 Review and Create

**Step 6: Review and create**

1. Review all settings
2. Click **Create web ACL**

✅ **Checkpoint:** Your WAF Web ACL is now protecting your ALB!

---

## Step 6: Test WAF Protection

**Goal:** Verify that WAF blocks malicious requests.

### 6.1 Get Your ALB DNS Name

From the ALB console, copy your DNS name:
```
waf-demo-alb-XXXXXX.us-east-1.elb.amazonaws.com
```

### 6.2 Test Normal Traffic (Should Pass)

Open your browser or use curl:

```bash
# Replace with your ALB DNS name
curl http://waf-demo-alb-XXXXXX.us-east-1.elb.amazonaws.com/
```

**Expected:** HTTP 200 OK - You see the demo page

### 6.3 Test SQL Injection (Should Block)

```bash
# SQL Injection - Basic
curl -v "http://YOUR-ALB-DNS/?id=1%20OR%201=1"

# SQL Injection - UNION
curl -v "http://YOUR-ALB-DNS/?id=1%20UNION%20SELECT%20*%20FROM%20users"

# SQL Injection - Comment
curl -v "http://YOUR-ALB-DNS/?id=1'%3B%20DROP%20TABLE%20users--"
```

**Expected:** HTTP 403 Forbidden

### 6.4 Test Cross-Site Scripting (Should Block)

```bash
# XSS - Script tag
curl -v "http://YOUR-ALB-DNS/?search=<script>alert('xss')</script>"

# XSS - Image tag with onerror
curl -v "http://YOUR-ALB-DNS/?search=<img%20src=x%20onerror=alert('xss')>"
```

**Expected:** HTTP 403 Forbidden

### 6.5 Test Path Traversal (Should Block)

```bash
# Path traversal attempt
curl -v "http://YOUR-ALB-DNS/../../../etc/passwd"
```

**Expected:** HTTP 403 Forbidden

### 6.6 View Blocked Requests in Console

1. Go to **WAF & Shield** console
2. Click on your web ACL: `waf-demo-web-acl`
3. Click **Overview** tab
4. Wait a few minutes for metrics to appear
5. You should see:
   - **Allowed requests**: Normal traffic
   - **Blocked requests**: Attack attempts

---

## Step 7: Add Rate Limiting Rule

**Goal:** Protect against HTTP floods by limiting requests per IP.

### 7.1 Add Custom Rule

1. In WAF console, go to your web ACL
2. Click **Rules** tab
3. Click **Add rules** → **Add my own rules and rule groups**

### 7.2 Configure Rate-Based Rule

| Field | Value |
|-------|-------|
| Rule type | **Rate-based rule** |
| Name | `RateLimitRule` |
| Rate limit | `100` (requests per 5 minutes) |
| Request aggregation | **Source IP address** |
| Action | **Block** |

### 7.3 Save and Deploy

1. Click **Add to web ACL**
2. Click **Save**

### 7.4 Test Rate Limiting

Run multiple requests quickly:

```bash
# Run this in a loop (PowerShell)
for ($i=1; $i -le 150; $i++) {
    Write-Host "Request $i"
    curl "http://YOUR-ALB-DNS/" -UseBasicParsing | Out-Null
}
```

After ~100 requests, you should start getting HTTP 403 (blocked by rate limiting).

---

## Step 8: Add Geo Blocking Rule

**Goal:** Block or allow traffic from specific countries.

### 8.1 Add Custom Rule

1. In your web ACL, click **Add rules** → **Add my own rules and rule groups**
2. Select **Rule builder**

### 8.2 Configure Geo Rule

| Field | Value |
|-------|-------|
| Name | `GeoBlockRule` |
| Type | **Regular rule** |
| Inspect | **Originates from a country in** |
| Countries | Select countries to block (e.g., XX for testing) |
| Action | **Block** |

> **Note:** For testing, select a country you're NOT in. To find your country, check: https://whatismycountry.com/

### 8.3 Alternative: Geo Allow List

If you want to **only allow** specific countries:

| Field | Value |
|-------|-------|
| Inspect | **Does NOT originate from a country in** |
| Countries | Select allowed countries |
| Action | **Block** |

---

## Step 9: Add IP Block List

**Goal:** Block specific IP addresses.

### 9.1 Create IP Set

1. In WAF console, go to **IP sets** (left menu)
2. Click **Create IP set**

| Field | Value |
|-------|-------|
| Name | `BlockedIPs` |
| Scope | Regional |
| IP addresses | Add IPs (e.g., `192.0.2.0/24` for testing) |

3. Click **Create IP set**

### 9.2 Add Rule Using IP Set

1. Go back to your web ACL
2. Click **Add rules** → **Add my own rules and rule groups**
3. Select **Rule Builder**

| Field | Value |
|-------|-------|
| Name | `IPBlockRule` |
| Inspect | **Originates from an IP address in** |
| IP set | Select `BlockedIPs` |
| Action | **Block** |

4. Click **Add to web ACL**
5. Click **Save**

---

## Monitoring and Logs

### View CloudWatch Metrics

1. Go to **CloudWatch** console
2. Navigate to **Metrics** → **All metrics**
3. Search for: `waf-demo-web-acl`
4. You'll see:
   - `BlockedRequests` - Blocked traffic count
   - `AllowedRequests` - Allowed traffic count
   - `CountedRequests` - Counted traffic count

### Enable WAF Logging

1. In WAF console, go to your web ACL
2. Click **Logging and metrics** tab
3. Click **Enable logging**
4. Select destination:
   - **S3 bucket** (recommended for storage)
   - **CloudWatch Logs** (for real-time analysis)
5. Click **Enable**

### View Sample Requests

1. In your web ACL, click **Overview**
2. Scroll to **Sampled requests**
3. You'll see actual blocked/allowed requests with details

---

## Clean Up Resources

⚠️ **Important:** Always clean up to avoid ongoing charges (~$35/month)

### Delete Order

Follow this order to avoid dependency errors:

### 1. Delete WAF Web ACL

1. Go to WAF console
2. Select your web ACL
3. Click **Delete**
4. Type `delete` to confirm

### 2. Delete Load Balancer

1. Go to EC2 console → Load Balancers
2. Select `waf-demo-alb`
3. Click **Delete**
4. Click **Delete** again to confirm

### 3. Delete Target Group

1. Go to EC2 console → Target Groups
2. Select `waf-demo-tg`
3. Click **Delete**
4. Click **Delete** to confirm

### 4. Terminate EC2 Instance

1. Go to EC2 console → Instances
2. Select `waf-demo-nginx`
3. Click **Instance state** → **Terminate instance**
4. Click **Terminate**

### 5. Delete Security Groups

1. Go to VPC console → Security Groups
2. Select `waf-demo-ec2-sg`
3. Click **Delete**
4. Repeat for `waf-demo-alb-sg`

### 6. Delete Key Pair

1. Go to EC2 console → Key Pairs
2. Select `waf-demo-key`
3. Click **Delete**

### 7. Delete VPC

1. Go to VPC console → Your VPCs
2. Select `waf-demo-vpc`
3. Click **Actions** → **Delete VPC**
4. Click **Delete**

> **Note:** This automatically deletes associated subnets, route tables, and internet gateway.

---

## Summary

### What You Learned

✅ What AWS WAF is and why it's important
✅ How to create and configure Web ACLs
✅ Adding AWS Managed Rules for protection
✅ Creating custom rules (rate limiting, geo blocking, IP blocking)
✅ Testing WAF with various attack patterns
✅ Monitoring with CloudWatch
✅ Proper resource cleanup

### Key Takeaways

| Concept | Key Point |
|---------|-----------|
| **Web ACL** | Container for rules; attach to resources |
| **Managed Rules** | AWS-maintained, updated for new threats |
| **Priority** | Rules evaluated in order (1 = highest) |
| **Default Action** | What happens when no rules match |
| **Logging** | Enable for visibility and debugging |

### Next Steps

- **Explore Bot Control** - Advanced bot detection
- **Add CAPTCHA Actions** - Challenge suspicious requests
- **Integrate Shield** - DDoS protection for WAF
- **Use CloudFormation** - Infrastructure as Code for WAF

---

## Quick Reference

### AWS Console URLs

| Service | URL |
|---------|-----|
| WAF | https://console.aws.amazon.com/wafv2/ |
| EC2 | https://console.aws.amazon.com/ec2/ |
| VPC | https://console.aws.amazon.com/vpc/ |
| CloudWatch | https://console.aws.amazon.com/cloudwatch/ |

### Attack Testing URLs

Replace `YOUR-ALB-DNS` with your actual ALB DNS name:

```
# Normal (should pass)
http://YOUR-ALB-DNS/

# SQL Injection (should block)
http://YOUR-ALB-DNS/?id=1%20OR%201=1

# XSS (should block)
http://YOUR-ALB-DNS/?search=<script>alert(1)</script>

# Path Traversal (should block)
http://YOUR-ALB-DNS/../../../etc/passwd
```

---

**Happy Learning! 🚀**

Remember to clean up resources when done to avoid charges.
