# AWS Verified Access နှင့် Zero Trust Architecture - Console Step-by-Step Guide

AWS Management Console ကို အသုံးပြုပြီး Zero Trust Architecture ကို အကောင်အထည်ဖော်ခြင်း လမ်းညွှန်။

---

## 📋 မာတိကာ

- [ဘာလဲ။ (What)](#ဘာလဲ-what)
- [ဘာလောက်အရေးကြီးသလဲ။ (Why)](#ဘာလောက်အရေးကြီးသလဲ-why)
- [Architecture Overview](#architecture-overview)
- [Lab Setup - Step by Step](#lab-setup---step-by-step)
- [Troubleshooting](#troubleshooting)
- [Clean Up](#clean-up)

---

## ဘာလဲ။ (What)

### Zero Trust Architecture ဆိုတာဘာလဲ။

**Zero Trust Architecture** ဆိုတာ ကွန်ရက် လုံခြုံရေး မော်ဒယ်အသစ်တစ်ခုဖြစ်ပါတယ်။

> **"မည်သူ့ကိုမျှ ယုံကြည်ခြင်းမပြု၊ အားလုံးကို စစ်ဆေးပါ"**

| Traditional VPN | Zero Trust |
|----------------|------------|
| 🔓 Network ထဲဝင်ရင် အားလုံး ယုံကြည် | 🔒 အားလုံးကို စစ်ဆေးမှ ဝင်ခွင့်ပေး |
| 🎣 Phishing attack ဖြစ်ရင် တစ်ခုလုံး ဝင်သွား | 🛡️ Device + Identity + Context စစ်ဆေး |
| 🏢 Office ကနေ ဝင်တယ်ဆိုပြီး ယုံကြည် | 🌐 Location မခွဲခြား၊ အားလုံး စစ်ဆေး |

### AWS Verified Access ဆိုတာဘာလဲ။

**AWS Verified Access** ဆိုတာ AWS က ပေးထားတဲ့ Zero Trust implementation service တစ်ခုဖြစ်ပါတယ်။

| Feature | Description |
|---------|-------------|
| ✅ **Reverse Proxy** | Application ရဲ့ ရှေ့မှာ ခုံထိုးသည် |
| ✅ **Policy Enforcement** | Access rules တွေ စစ်ဆေးသည် |
| ✅ **No Code Required** | Developer တွေက auth code ရေးစရာ မလို |
| ✅ **Integration** | IdP, Device Trust Provider တွေနဲ့ ချိတ်ဆက်သည် |

---

## ဘာလောက်အရေးကြီးသလဲ။ (Why)

### ရိုးရိုး VPN စနစ်ရဲ့ ပြဿနာများ

| ပြဿနာ | ရှင်းလင်းချက် |
|---------|-------------|
| 🎣 **Phishing Vulnerability** | Username/Password တစ်ခုတည်းနဲ့ တစ်ခုလုံးဝင်နိုင် |
| 🔧 **Operational Overhead** | Firewall rules နှင့် VPN access lists စီမံခန့်ခွဲရတာ ခက်ခဲ |
| 📱 **Remote Work Challenge** | Remote devices တွေက အမြဲတမ်း လုံခြုံမှုမရှိ |
| 🏢 **Perimeter Illusion** | Company network ထဲမှာ ယုံကြည်တဲ့ ယုံကြည်ချက် မှားယွင်း |

### Zero Trust သုံးတာ ဘာကောင်းသလဲ

| အကျိုးကျေးဇူး | ရှင်းလင်းချက် |
|-------------|-------------|
| 🔒 **မည်သူ့ကိုမျှ ယုံကြည်ခြင်းမပြု** | အားလုံးကို စစ်ဆေးမှ ဝင်ခွင့်ပေး |
| 🎯 **Least Privilege Access** | လိုအပ်တာလောက်ပဲ ခွင့်ပြု |
| 📊 **Measurable Security** | Policy performance တွေကို တိုင်းတာနိုင် |
| 🔄 **Real-time Response** | Device ပြဿနာရင် ချက်ချင်း access ပိတ် |

---

## Architecture Overview

### What We'll Build

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                    Zero Trust Architecture with AWS Console                   │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                              │
│   Internet                                                                   │
│       │                                                                      │
│       ▼                                                                      │
│   ┌─────────────────────────────────────────────────────────────────────┐   │
│   │                    AWS Cloud                                         │   │
│   │                                                                     │   │
│   │   ┌─────────────────────────────────────────────────────────────┐   │   │
│   │   │              AWS Verified Access                            │   │   │
│   │   │                                                             │   │   │
│   │   │   ┌─────────────────────────────────────────────────────┐   │   │   │
│   │   │   │            Policy Enforcement Point                  │   │   │   │
│   │   │   │                                                      │   │   │   │
│   │   │   │  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐  │   │   │   │
│   │   │   │  │  Identity   │  │   Device    │  │   Context   │  │   │   │   │
│   │   │   │  │   Check     │  │   Posture   │  │   Check     │  │   │   │   │
│   │   │   │  │             │  │             │  │             │  │   │   │   │
│   │   │   │  │  - Okta     │  │  - CrowdStr │  │  - IP/Time  │  │   │   │   │
│   │   │   │  │  - Azure AD │  │  - Jamf     │  │  - Location │  │   │   │   │
│   │   │   │  └─────────────┘  └─────────────┘  └─────────────┘  │   │   │   │
│   │   │   │                                                      │   │   │   │
│   │   │   │              ✓ All checks passed                     │   │   │   │
│   │   │   └──────────────────────────────────────────────────────┘   │   │   │
│   │   │                          │                                   │   │   │
│   │   └──────────────────────────┼───────────────────────────────────┘   │   │
│   │                              │                                       │   │
│   │                              ▼                                       │   │
│   │   ┌─────────────────────────────────────────────────────────────┐   │   │
│   │   │                     VPC (Private)                           │   │   │
│   │   │                                                             │   │   │
│   │   │   ┌──────────────────────────────────────────────────────┐  │   │   │
│   │   │   │            Internal Application Load Balancer          │  │   │   │
│   │   │   │                                                      │  │   │   │
│   │   │   │    ┌─────────────┐         ┌─────────────┐           │  │   │   │
│   │   │   │    │  EC2 #1     │         │  EC2 #2     │           │  │   │   │
│   │   │   │    │  ┌───────┐  │         │  ┌───────┐  │           │  │   │   │
│   │   │   │    │  │ Nginx │  │         │  │ Nginx │  │           │  │   │   │
│   │   │   │    │  │ :80   │  │         │  │ :80   │  │           │  │   │   │
│   │   │   │    │  └───────┘  │         │  └───────┘  │           │  │   │   │
│   │   │   │    └─────────────┘         └─────────────┘           │  │   │   │
│   │   │   └──────────────────────────────────────────────────────┘  │   │   │
│   │   │                                                             │   │   │
│   │   └─────────────────────────────────────────────────────────────┘   │   │
│   │                                                                     │   │
│   └─────────────────────────────────────────────────────────────────────┘   │
│                                                                              │
└─────────────────────────────────────────────────────────────────────────────┘
```

### Access Flow

```
User Request → AWS Verified Access → Policy Evaluation → Access Decision
                       │
                       ├── 1. Identity Check (IdP)
                       ├── 2. Device Check (DTP)
                       └── 3. Context Check (Time, IP, Location)
```

---

## Lab Setup - Step by Step

### Prerequisites

| Requirement | Description |
|-------------|-------------|
| ✅ **AWS Account** | Create at https://aws.amazon.com/free/ |
| ✅ **AWS Console Access** | Your login credentials |
| ✅ **Region** | us-east-1 (N. Virginia) recommended |

### Why AWS Cognito Instead of Okta/Azure AD?

| Okta / Azure AD | AWS Cognito |
|----------------|-------------|
| ❌ Separate account needed | ✅ Same AWS account |
| ❌ External service | ✅ AWS native service |
| ❌ Complex setup | ✅ Simple console setup |
| ❌ Trial limits | ✅ Free tier: 50,000 MAU |

**အကျဉ်းချုပ်:** AWS Cognito က AWS account တစ်ခုတည်းနဲ့ အားလုံး လုပ်ဆောင်နိုင်ပါတယ်။

---

## Step 1: Create VPC

**Goal:** Create network infrastructure for the demo.

### 1.1 Navigate to VPC Console

1. Open AWS Console: https://console.aws.amazon.com/
2. Search for **VPC** and click it
3. Make sure region is **us-east-1**

### 1.2 Create VPC and Resources

1. Click **Create VPC** (orange button)
2. Select **VPC and more**
3. Fill in the form:

| Field | Value |
|-------|-------|
| Name tag auto-generation | `zero-trust-demo` |
| Number of Availability Zones | 2 |
| Number of public subnets | 2 |
| Number of private subnets | 2 |
| NAT gateways | None |
| VPC endpoints | None |

4. Click **Create VPC**
5. Wait for creation to complete

### 1.3 Verify Resources Created

You should see:
- ✅ VPC: `zero-trust-demo-vpc`
- ✅ Public Subnets: `zero-trust-demo-public-subnet-1a`, `zero-trust-demo-public-subnet-1b`
- ✅ Private Subnets: `zero-trust-demo-private-subnet-1a`, `zero-trust-demo-private-subnet-1b`
- ✅ Internet Gateway: `zero-trust-demo-igw`

---

## Step 2: Create Security Groups

**Goal:** Create firewall rules for the components.

### 2.1 Navigate to Security Groups

1. In VPC Console, go to **Security** → **Security Groups**
2. Click **Create security group**

### 2.2 Create Security Group for Nginx EC2

| Field | Value |
|-------|-------|
| Security group name | `nginx-servers-sg` |
| Description | `Security group for Nginx servers` |
| VPC | Select `zero-trust-demo-vpc` |

**Inbound Rules:**

| Type | Protocol | Port | Source | Description |
|------|----------|------|--------|-------------|
| HTTP | TCP | 80 | `internal-alb-sg` | Traffic from Internal ALB |
| SSH | TCP | 22 | `0.0.0.0/0` | SSH access (for demo) |

**Outbound Rules:**

| Type | Protocol | Port | Destination |
|------|----------|------|-------------|
| All traffic | All | All | `0.0.0.0/0` |

Click **Create security group**

### 2.3 Create Security Group for Internal ALB

Click **Create security group** again:

| Field | Value |
|-------|-------|
| Security group name | `internal-alb-sg` |
| Description | `Security group for Internal ALB` |
| VPC | Select `zero-trust-demo-vpc` |

**Inbound Rules:**

| Type | Protocol | Port | Source | Description |
|------|----------|------|--------|-------------|
| HTTP | TCP | 80 | `verified-access-sg` | Traffic from Verified Access |

**Outbound Rules:**

| Type | Protocol | Port | Destination |
|------|----------|------|-------------|
| HTTP | TCP | 80 | `nginx-servers-sg` | Traffic to Nginx |

Click **Create security group**

### 2.4 Create Security Group for Verified Access

Click **Create security group** again:

| Field | Value |
|-------|-------|
| Security group name | `verified-access-sg` |
| Description | `Security group for Verified Access` |
| VPC | Select `zero-trust-demo-vpc` |

**Inbound Rules:**

| Type | Protocol | Port | Source | Description |
|------|----------|------|--------|-------------|
| HTTPS | TCP | 443 | `0.0.0.0/0` | HTTPS from internet |

**Outbound Rules:**

| Type | Protocol | Port | Destination |
|------|----------|------|-------------|
| HTTP | TCP | 80 | `internal-alb-sg` | Traffic to Internal ALB |

Click **Create security group**

---

## Step 3: Launch EC2 Instances with Nginx

**Goal:** Create web servers running Nginx.

### 3.1 Navigate to EC2 Console

1. In AWS Console search, type **EC2** and click it
2. Click **Launch Instance**

### 3.2 Configure Instance

**Step 1: Name and tags**
- Name: `nginx-server-1`

**Step 2: Choose AMI**
- Select: **Amazon Linux 2023 AMI**

**Step 3: Choose Instance Type**
- Select: **t2.micro** or **t3.micro**

**Step 4: Key Pair**
- Click **Create new key pair**
- Name: `zero-trust-demo-key`
- Type: RSA
- Format: .pem
- Click **Create key pair**
- ⚠️ Save the downloaded key file!

**Step 5: Network Settings**
- VPC: Select `zero-trust-demo-vpc`
- Subnet: Select `zero-trust-demo-private-subnet-1a`
- Auto-assign public IP: **Disable** (internal only)
- Security group: **Select existing** → `nginx-servers-sg`

**Step 6: User Data (IMPORTANT!)**
Click **Advanced details** → Scroll to **User data**

Paste this script:

```bash
#!/bin/bash
yum update -y
yum install -y nginx
systemctl start nginx
systemctl enable nginx

# Create demo web page
cat > /usr/share/nginx/html/index.html << 'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>Zero Trust Demo - Internal App</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background: linear-gradient(135deg, #1a1a2e 0%, #16213e 100%);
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
        h1 { font-size: 2.5em; margin-bottom: 10px; }
        .status {
            background: rgba(0, 255, 0, 0.2);
            padding: 15px 30px;
            border-radius: 10px;
            margin-top: 20px;
            display: inline-block;
        }
        .protected {
            color: #4CAF50;
            font-size: 1.2em;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>🔒 Zero Trust Demo</h1>
        <p>Internal Application Server</p>
        <div class="status">
            <span class="protected">✓ Protected by AWS Verified Access</span>
        </div>
        <p style="margin-top: 30px; opacity: 0.7;">
            Server: nginx-server-1<br>
            Access: Zero Trust Enabled
        </p>
    </div>
</body>
</html>
EOF

# Health check endpoint
cat > /usr/share/nginx/html/health << 'EOF'
healthy
EOF

echo "Nginx setup completed" >> /var/log/user-data.log
```

### 3.3 Launch Instance

1. Click **Launch Instance**
2. Wait for instance state to become **Running**
3. Repeat for second instance: `nginx-server-2` (use different private subnet)

✅ **Checkpoint:** You have 2 EC2 instances running Nginx

---

## Step 4: Create Internal Application Load Balancer

**Goal:** Create an internal ALB to distribute traffic to Nginx servers.

### 4.1 Navigate to Load Balancers

1. In EC2 Console, go to **Load Balancing** → **Target Groups**
2. Click **Create target group**

### 4.2 Create Target Group

| Field | Value |
|-------|-------|
| Choose a target type | **Instances** |
| Target group name | `nginx-targets` |
| Protocol | HTTP |
| Port | 80 |
| VPC | `zero-trust-demo-vpc` |
| Health check path | `/health` |
| Health check interval | 30 seconds |
| Healthy threshold | 2 |
| Unhealthy threshold | 3 |

1. Click **Next**
2. Select both EC2 instances: `nginx-server-1`, `nginx-server-2`
3. Click **Include as pending below**
4. Click **Create target group**

### 4.3 Create Internal Load Balancer

1. Go to **Load Balancing** → **Load Balancers**
2. Click **Create Load Balancer**
3. Under **Application Load Balancer**, click **Create**

**Basic Configuration:**

| Field | Value |
|-------|-------|
| Load balancer name | `internal-nginx-alb` |
| Scheme | **Internal** (IMPORTANT!) |
| IP address type | IPv4 |

**Network Mapping:**

| Field | Value |
|-------|-------|
| VPC | `zero-trust-demo-vpc` |
| Mappings | Select both private subnets |

**Security Groups:**

- Remove default security group
- Select `internal-alb-sg`

**Listeners:**

| Protocol | Port | Default action |
|----------|------|----------------|
| HTTP | 80 | Forward to `nginx-targets` |

4. Click **Create Load Balancer**
5. Wait for state to become **Active**

### 4.4 Get Internal ALB DNS Name

1. Select your load balancer
2. Copy the **DNS name** (e.g., `internal-nginx-alb-xxx.us-east-1.elb.amazonaws.com`)

✅ **Checkpoint:** Internal ALB is created and targets are healthy

---

## Step 6: Create AWS Cognito User Pool (Identity Provider)

**Goal:** Configure how users authenticate using AWS Cognito (free, no external account needed).

### 6.1 Navigate to Cognito

1. In AWS Console search, type **Cognito** and click it
2. Click **Create user pool**

### 6.2 Configure Sign-in Options

| Step | Settings |
|------|----------|
| **Sign-in options** | ✅ Email (select only this) |
| **Password policy mode** | Cognito defaults |
| **MFA enforcement** | No MFA (for lab) |
| **User account recovery** | Email only |

Click **Next**

### 6.3 Configure Sign-up Experience

| Setting | Value |
|---------|-------|
| **Self-registration** | Enable |
| **Attributes to verify** | No verification (for lab) |
| **Attributes** | Email (required), Name (optional) |

Click **Next**

### 6.4 Configure Message Delivery

| Setting | Value |
|---------|-------|
| **Email provider** | Send email with Cognito (free tier) |
| **SES region** | Default |

Click **Next**

### 6.5 Integrate App

| Setting | Value |
|---------|-------|
| **User pool name** | `zero-trust-users` |
| **Hosted authentication pages** | Use the Cognito hosted UI |
| **Domain** | `zero-trust-demo` (or your preferred name) |
| **Initial app client** | **Public client** |
| **App client name** | `verified-access-client` |
| **Client secret** | **Don't generate a client secret** |

Click **Next**

### 6.6 Review and Create

1. Review all settings
2. Click **Create user pool**

### 6.7 Get Cognito Values

After creation, note these values:

**Navigate to:** Cognito → User pools → `zero-trust-users` → App integration

| Value | Where to Find | Example |
|-------|--------------|---------|
| **User Pool ID** | User pool overview | `us-east-1_XyZ123AbC` |
| **Client ID** | App clients → Client ID | `1234567890abcdefghijklmnopqrstuvwxyz` |
| **Issuer URL** | App integration → Domain | `https://cognito-idp.us-east-1.amazonaws.com/us-east-1_XyZ123AbC` |

### 6.8 Create Test User

1. Go to Cognito → User pools → `zero-trust-users` → Users
2. Click **Create user**

| Field | Value |
|-------|-------|
| **Email** | `testuser@example.com` |
| **Password** | `Test@12345` |
| **Email verified** | ✅ Mark as verified |

3. Click **Create user**

✅ **Checkpoint:** You have a Cognito User Pool with a test user

---

## Step 7: Create Verified Access Trust Provider

**Goal:** Connect Cognito to Verified Access.

### 7.1 Navigate to Verified Access

1. In AWS Console search, type **Verified Access** and click it
2. Make sure region is **us-east-1**

### 7.2 Create Verified Access Instance

1. Click **Create instance**

| Field | Value |
|-------|-------|
| Name | `production-verified-access` |
| Description | `Production Zero Trust Access` |

2. Click **Create instance**

### 7.3 Create Trust Provider

1. Click **Trust providers** in the left menu
2. Click **Create trust provider**

| Field | Value |
|-------|-------|
| Name | `CognitoIdP` |
| Trust provider type | **User identity** |
| User identity provider | **OpenID Connect (OIDC)** |

**OIDC Configuration:**

| Field | Value | Where to Get |
|-------|-------|--------------|
| Issuer | `https://cognito-idp.us-east-1.amazonaws.com/us-east-1_XyZ123AbC` | From Step 6.7 |
| Client ID | `1234567890abcdefghijklmnopqrstuvwxyz` | From Step 6.7 |
| Client secret | Leave empty | Cognito public client doesn't need this |

3. Click **Create trust provider**

### 7.4 Attach Trust Provider to Instance

1. Go back to **Verified Access instances**
2. Click on your instance `production-verified-access`
3. Click **Trust providers** tab
4. Click **Associate trust provider**
5. Select `CognitoIdP`
6. Click **Associate**

✅ **Checkpoint:** Verified Access is connected to Cognito

---

## Step 8: Create Verified Access Group

**Goal:** Define access policies.

### 8.1 Navigate to Groups

1. In Verified Access console, click **Groups** in the left menu
2. Click **Create group**

### 8.2 Configure Group

| Field | Value |
|-------|-------|
| Name | `internal-apps-group` |
| Verified Access instance | Select `production-verified-access` |

### 8.3 Define Policy (Cedar Policy)

In the **Policy** section, write Cedar policies.

**Example Policy 1: Basic Access (Email Verified)**

```cedar
permit (
    principal,
    action == Action::"access",
    resource
)
when {
    context.idp.email_verified == true
};
```

**Example Policy 2: Specific Email Domain**

```cedar
permit (
    principal,
    action == Action::"access",
    resource
)
when {
    context.idp.email_verified == true
    && context.idp.email like "*@example.com"
};
```

**Example Policy 3: Specific User**

```cedar
permit (
    principal,
    action == Action::"access",
    resource
)
when {
    context.idp.email == "testuser@example.com"
};

forbid (
    principal,
    action,
    resource
)
when {
    context.idp.email_verified == false
};
```

**Policy Explanation (မြန်မာလို ရှင်းပြချက်):**

| Policy Part | Description | မြန်မာလိုရှင်းပြချက် |
|-------------|-------------|-------------------|
| `permit` | Allow access | ခွင့်ပြုသည် |
| `forbid` | Deny access | တားမြစ်သည် |
| `principal` | Who is requesting | မည်သူ |
| `action` | What action | ဘာလုပ်မည် |
| `resource` | What resource | ဘယ်အရာ |
| `when` | Condition | ဘယ်အခါ |
| `context.idp.email_verified` | Email verified status | Email အတည်ပြုပြီးပြီလား |
| `context.idp.email` | User's email | အသုံးပြုသူ email |

### 8.4 Create Group

1. Click **Create group**

---

## Step 9: Create Verified Access Endpoint

**Goal:** Connect Verified Access to Internal ALB.

### 9.1 Navigate to Endpoints

1. In Verified Access console, click **Endpoints** in the left menu
2. Click **Create endpoint**

### 9.2 Configure Endpoint

**Basic Configuration:**

| Field | Value |
|-------|-------|
| Name | `nginx-internal-endpoint` |
| Verified Access group | Select `internal-apps-group` |
| Application domain | `internal-app.yourcompany.com` |

**Endpoint Configuration:**

| Field | Value |
|-------|-------|
| Endpoint type | **Load balancer** |

**Load Balancer Options:**

| Field | Value |
|-------|-------|
| Load balancer | Select `internal-nginx-alb` |
| Protocol | HTTP |
| Port | 80 |

**Network Configuration:**

| Field | Value |
|-------|-------|
| VPC | `zero-trust-demo-vpc` |
| Subnets | Select both public subnets |
| Security groups | Select `verified-access-sg` |

### 9.3 Create Endpoint

1. Click **Create endpoint**
2. Wait for status to become **Active**

### 9.4 Get Endpoint Domain

After creation, you'll see:
- **Endpoint ID**: `vae-xxxxxxxxxxxx`
- **Endpoint domain**: `vae-xxx.region.verified-access.amazonaws.com`
- **Application domain**: `internal-app.yourcompany.com`

---

## Step 10: Configure DNS (Route 53)

**Goal:** Point your domain to Verified Access.

### 10.1 Navigate to Route 53

1. In AWS Console search, type **Route 53** and click it
2. Go to **Hosted zones**

### 10.2 Create Hosted Zone (if needed)

1. Click **Create hosted zone**

| Field | Value |
|-------|-------|
| Domain name | `yourcompany.com` |
| Type | **Public hosted zone** |

2. Click **Create hosted zone**

### 10.3 Create DNS Record

1. Click **Create record**

| Field | Value |
|-------|-------|
| Record name | `internal-app` |
| Record type | **CNAME** |
| Value | Your Verified Access endpoint domain |
| TTL | 300 |

2. Click **Create records**

---

## Step 11: Test Access

### Important: URL to Access

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                    WHICH URL TO USE?                                         │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                              │
│   ✅ CORRECT: Use Verified Access Endpoint URL                               │
│      https://vae-xxx.region.verified-access.amazonaws.com                   │
│      OR (if custom domain configured)                                        │
│      https://app.yourcompany.com                                             │
│                                                                              │
│   ❌ WRONG: Do NOT use Internal ALB URL directly                             │
│      http://internal-nginx-alb-xxx.region.elb.amazonaws.com                 │
│                                                                              │
│      Reason: Internal ALB has no public access!                              │
│              - Scheme: Internal (not internet-facing)                        │
│              - Security Group: Only allows Verified Access traffic           │
│                                                                              │
└─────────────────────────────────────────────────────────────────────────────┘
```

### 11.1 Access the Application

1. Open a browser (incognito/private mode recommended)
2. Navigate to: `https://vae-xxx.region.verified-access.amazonaws.com`
   - Or your custom domain: `https://internal-app.yourcompany.com`

### 11.2 Detailed Redirect Flow (အသေးစိတ် Redirect ဖြစ်ပုံ)

#### URL Structure နှင့် အသုံးပြုပုံ

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                         URL ACCESS FLOW                                       │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                              │
│  Step 1: User opens browser                                                  │
│          │                                                                   │
│          ▼                                                                   │
│  ┌─────────────────────────────────────────────────────────────────────┐    │
│  │  User enters Verified Access URL (NOT ALB URL!)                     │    │
│  │                                                                     │    │
│  │  ✅ CORRECT: https://vae-xxx.us-east-1.verified-access.amazonaws.com│    │
│  │  ✅ OR:        https://internal-app.yourcompany.com (custom domain) │    │
│  │                                                                     │    │
│  │  ❌ WRONG:     http://internal-nginx-alb-xxx.elb.amazonaws.com      │    │
│  │               (This will NOT work - Internal ALB!)                  │    │
│  └─────────────────────────────────────────────────────────────────────┘    │
│                                                                              │
└─────────────────────────────────────────────────────────────────────────────┘
```

#### Complete Redirect Flow Step-by-Step

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                    STEP-BY-STEP REDIRECT FLOW                                 │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                              │
│  STEP 1: User Access                                                         │
│  ─────────────────────────────────────────────────────────────────────────  │
│  User types: https://vae-xxx.us-east-1.verified-access.amazonaws.com        │
│                                                                              │
│          ┌─────────┐                                                         │
│          │ Browser │                                                         │
│          └────┬────┘                                                         │
│               │ HTTPS Request                                                │
│               ▼                                                              │
│  STEP 2: Verified Access Receives Request                                    │
│  ─────────────────────────────────────────────────────────────────────────  │
│  Verified Access checks: "Is this user authenticated?"                       │
│                                                                              │
│          ┌─────────────────────┐                                             │
│          │   Verified Access   │                                             │
│          │   (No session yet)  │                                             │
│          └──────────┬──────────┘                                             │
│                     │                                                        │
│                     │ "User not authenticated"                               │
│                     │ "Redirect to IdP (Cognito)"                            │
│                     ▼                                                        │
│  STEP 3: Redirect to Cognito Login                                           │
│  ─────────────────────────────────────────────────────────────────────────  │
│  Browser receives 302 Redirect to:                                           │
│  https://zero-trust-demo.auth.us-east-1.amazoncognito.com/login             │
│  ?client_id=xxx                                                              │
│  &redirect_uri=https://vae-xxx.../oauth2/callback                           │
│  &response_type=code                                                         │
│                                                                              │
│          ┌─────────────────┐                                                 │
│          │  Cognito Login  │                                                 │
│          │     Page        │                                                 │
│          └────────┬────────┘                                                 │
│                   │                                                          │
│                   │ User enters: testuser@example.com / Test@12345          │
│                   ▼                                                          │
│  STEP 4: Cognito Authentication                                              │
│  ─────────────────────────────────────────────────────────────────────────  │
│  Cognito verifies:                                                           │
│  - Email exists? ✅                                                          │
│  - Password correct? ✅                                                      │
│  - Email verified? ✅                                                        │
│                                                                              │
│          ┌─────────────────┐                                                 │
│          │   Cognito       │                                                 │
│          │   (Auth OK)     │                                                 │
│          └────────┬────────┘                                                 │
│                   │                                                          │
│                   │ Generate authorization code                              │
│                   │ Redirect back to Verified Access                         │
│                   ▼                                                          │
│  STEP 5: Return to Verified Access with Auth Code                            │
│  ─────────────────────────────────────────────────────────────────────────  │
│  Browser receives 302 Redirect to:                                           │
│  https://vae-xxx.../oauth2/callback?code=AUTHORIZATION_CODE                 │
│                                                                              │
│          ┌─────────────────────┐                                             │
│          │   Verified Access   │                                             │
│          │   (Received code)   │                                             │
│          └──────────┬──────────┘                                             │
│                     │                                                        │
│                     │ Exchange code for tokens                               │
│                     │ Call Cognito token endpoint                           │
│                     ▼                                                        │
│  STEP 6: Token Exchange                                                       │
│  ─────────────────────────────────────────────────────────────────────────  │
│  Verified Access → Cognito: "Give me tokens for this code"                  │
│  Cognito → Verified Access: ID Token (contains user info)                   │
│                                                                              │
│          ┌─────────────────────┐                                             │
│          │   Verified Access   │                                             │
│          │   (Has user info)   │                                             │
│          └──────────┬──────────┘                                             │
│                     │                                                        │
│                     │ Now evaluate Cedar Policy                             │
│                     ▼                                                        │
│  STEP 7: Policy Evaluation                                                   │
│  ─────────────────────────────────────────────────────────────────────────  │
│  Cedar Policy Check:                                                        │
│  - context.idp.email_verified == true? ✅                                   │
│  - context.idp.email like "*@example.com"? ✅                               │
│                                                                              │
│                    ┌─────────────┐                                           │
│                    │   Policy    │                                           │
│                    │   Engine    │                                           │
│                    └──────┬──────┘                                           │
│                           │                                                  │
│                           │ All checks passed!                               │
│                           ▼                                                  │
│  STEP 8: Access Granted - Forward to Internal ALB                            │
│  ─────────────────────────────────────────────────────────────────────────  │
│  Verified Access creates session and forwards request to Internal ALB       │
│                                                                              │
│          ┌─────────────────────┐         ┌─────────────────┐                │
│          │   Verified Access   │ ──────▶ │  Internal ALB   │                │
│          │   (Access Allowed)  │         │  (Private)      │                │
│          └─────────────────────┘         └────────┬────────┘                │
│                                                 │                           │
│                                                 │ Forward to targets        │
│                                                 ▼                           │
│  STEP 9: Response from Nginx                                                  │
│  ─────────────────────────────────────────────────────────────────────────  │
│                                                                              │
│          ┌─────────────┐         ┌─────────────────┐                         │
│          │   Nginx     │ ◀────── │  Internal ALB   │                         │
│          │   Server    │         │                 │                         │
│          └──────┬──────┘         └─────────────────┘                         │
│                 │                                                            │
│                 │ Return HTML page                                          │
│                 ▼                                                            │
│          ┌─────────────┐                                                     │
│          │   Browser   │                                                     │
│          │  (Shows:    │                                                     │
│          │   "Zero     │                                                     │
│          │   Trust     │                                                     │
│          │   Demo")    │                                                     │
│          └─────────────┘                                                     │
│                                                                              │
└─────────────────────────────────────────────────────────────────────────────┘
```

#### Key Points to Remember (မှတ်သားရမည့်အချက်များ)

| အချက် | ရှင်းလင်းချက် |
|-------|-------------|
| **Verified Access URL** | ဤ URL ကိုသာ အသုံးပြုရမည် (Entry Point) |
| **Internal ALB URL** | ဤ URL ကို တိုက်ရိုက် ခေါ်၍ မရပါ (Internal scheme ဖြစ်သည်) |
| **Redirect ဖြစ်ပုံ** | Verified Access → Cognito → Verified Access → ALB |
| **Session** | ပထမအခေါ်တွင်သာ Login လိုသည်၊ နောက်တစ်ခေါ်တွင် Session ရှိနေပြီး Login မလိုပါ |

#### Why Internal ALB Cannot Be Accessed Directly?

```
┌─────────────────────────────────────────────────────────────────────────────┐
│           WHY INTERNAL ALB IS NOT ACCESSIBLE DIRECTLY                        │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                              │
│  Internal ALB Configuration:                                                │
│  ┌─────────────────────────────────────────────────────────────────────┐    │
│  │  Scheme: Internal (NOT internet-facing)                             │    │
│  │  DNS: internal-nginx-alb-xxx.us-east-1.elb.amazonaws.com           │    │
│  │  Subnets: Private subnets only                                       │    │
│  │  Security Group: Only allows traffic from Verified Access SG        │    │
│  └─────────────────────────────────────────────────────────────────────┘    │
│                                                                              │
│  What happens if you try to access Internal ALB directly?                   │
│                                                                              │
│  ❌ Browser → Internal ALB URL                                              │
│              │                                                               │
│              ▼                                                               │
│     Connection Timeout / DNS Resolution Failed                              │
│     (Because it's in private subnet, no public IP)                          │
│                                                                              │
│  ✅ Correct Flow:                                                            │
│     Browser → Verified Access (public) → Internal ALB (private)             │
│                                                                              │
└─────────────────────────────────────────────────────────────────────────────┘
```

#### Visual Flow Diagram

```
Browser → Verified Access → Authentication Required
                                    │
                                    ▼
                            ┌───────────────┐
                            │   Login Page  │
                            │   (Cognito)   │
                            └───────┬───────┘
                                    │
                                    ▼
                            ┌───────────────┐
                            │   Policy      │
                            │   Evaluation  │
                            └───────┬───────┘
                                    │
                    ┌───────────────┼───────────────┐
                    │               │               │
                    ▼               ▼               ▼
              ┌─────────┐    ┌─────────┐    ┌─────────┐
              │Identity │    │ Device  │    │ Context │
              │ Check   │    │ Check   │    │ Check   │
              └────┬────┘    └────┬────┘    └────┬────┘
                   │              │              │
                   └──────────────┼──────────────┘
                                  │
                    ┌─────────────┴─────────────┐
                    │                           │
                    ▼                           ▼
              ┌───────────┐              ┌───────────┐
              │  Access   │              │  Access   │
              │  Allowed  │              │  Denied   │
              └─────┬─────┘              └───────────┘
                    │
                    ▼
              ┌───────────┐
              │ Internal  │
              │    ALB    │
              └─────┬─────┘
                    │
                    ▼
              ┌───────────┐
              │  Nginx    │
              │  Servers  │
              └───────────┘
```

### 11.3 Expected Results

| Scenario | Result |
|----------|--------|
| Authenticated + Compliant Device | ✅ Access Allowed |
| Not Authenticated | 🚫 Redirect to IdP Login |
| Authenticated + Non-compliant Device | 🚫 Access Denied |
| Outside allowed countries | 🚫 Access Denied |

---

## Cedar Policy Examples (with Cognito)

### Example 1: Email Verified Users Only

```cedar
permit (
    principal,
    action == Action::"access",
    resource
)
when {
    context.idp.email_verified == true
};
```

**မြန်မာလို ရှင်းပြချက်:**
- Email အတည်ပြုပြီး users များကိုသာ ခွင့်ပြု
- Cognito တွင် email verified ဖြစ်ရမည်

### Example 2: Specific Email Domain

```cedar
permit (
    principal,
    action == Action::"access",
    resource
)
when {
    context.idp.email_verified == true
    && context.idp.email like "*@company.com"
};
```

**မြန်မာလို ရှင်းပြချက်:**
- @company.com domain ပါဝင်သော emails များကိုသာ ခွင့်ပြု

### Example 3: Specific User Access

```cedar
permit (
    principal,
    action == Action::"access",
    resource
)
when {
    context.idp.email == "admin@example.com"
    || context.idp.email == "developer@example.com"
};
```

**မြန်မာလို ရှင်းပြချက်:**
- admin@example.com နှင့် developer@example.com တို့ကိုသာ ခွင့်ပြု

### Example 4: Time-Based Access

```cedar
permit (
    principal,
    action == Action::"access",
    resource
)
when {
    context.idp.email_verified == true
    && context.current_time.hour >= 9
    && context.current_time.hour < 18
};

forbid (
    principal,
    action,
    resource
)
when {
    context.current_time.hour < 9
    || context.current_time.hour >= 18
};
```

**မြန်မာလို ရှင်းပြချက်:**
- နံနက် ၉ နာရီမှ ညနေ ၆ နာရီအတွင်းသာ ဝင်ခွင့်ပြု
- အချိန်ပြင်ပတွင် Access ပိတ်

### Cognito Available Attributes

| Attribute | Description | Example |
|-----------|-------------|---------|
| `context.idp.email` | User's email | `user@example.com` |
| `context.idp.email_verified` | Email verified status | `true` / `false` |
| `context.idp.sub` | User's unique ID | `a1b2c3d4-...` |
| `context.idp.name` | User's name | `John Doe` |
| `context.current_time` | Current time | For time-based rules |

---

## Monitoring and Logs

### View Verified Access Logs

1. In Verified Access console, go to **Logging**
2. Enable logging to:
   - **CloudWatch Logs** (real-time)
   - **S3** (long-term storage)

### CloudWatch Metrics

Navigate to CloudWatch → Metrics → Verified Access:

| Metric | Description |
|--------|-------------|
| `AccessGranted` | Successful access count |
| `AccessDenied` | Denied access count |
| `PolicyEvaluationLatency` | Policy check time |
| `RequestCount` | Total request count |

### Create CloudWatch Alarm

1. Go to **CloudWatch** → **Alarms**
2. Click **Create alarm**

**Example Alarm - High Access Denied:**

| Field | Value |
|-------|-------|
| Metric | `AccessDenied` |
| Statistic | Sum |
| Period | 5 minutes |
| Threshold | > 10 |
| Action | Send notification (SNS) |

---

## Troubleshooting

### Issue 1: Access Denied for Valid Users

| Check | Action |
|-------|--------|
| Policy configuration | Review Cedar policy in group |
| IdP integration | Check IdP configuration |
| Device compliance | Verify device trust provider |

**Console Steps:**
1. Go to Verified Access → Groups
2. Click on your group
3. Review policy document
4. Check CloudWatch logs for details

### Issue 2: 502 Bad Gateway

| Check | Action |
|-------|--------|
| ALB target health | EC2 → Target Groups → Health status |
| Security groups | Verify SG rules allow traffic |
| Nginx status | SSH to EC2, check nginx status |

**Console Steps:**
1. EC2 Console → Target Groups → `nginx-targets`
2. Click **Targets** tab
3. Check health status of each target

### Issue 3: DNS Not Resolving

| Check | Action |
|-------|--------|
| Route 53 record | Verify CNAME record |
| Domain propagation | Wait for DNS propagation |
| Endpoint status | Check Verified Access endpoint |

---

## Clean Up

⚠️ **Important:** Clean up resources to avoid charges.

### Delete Order

### 1. Delete Verified Access Endpoint

1. Verified Access Console → **Endpoints**
2. Select `nginx-internal-endpoint`
3. Click **Delete**
4. Confirm deletion

### 2. Delete Verified Access Group

1. Verified Access Console → **Groups**
2. Select `internal-apps-group`
3. Click **Delete**

### 3. Disassociate Trust Provider

1. Verified Access Console → **Instances**
2. Click your instance → **Trust providers** tab
3. Disassociate `CorporateIdP`

### 4. Delete Trust Provider

1. Verified Access Console → **Trust providers**
2. Select `CorporateIdP`
3. Click **Delete**

### 4. Delete Cognito User Pool

1. Cognito Console → **User pools**
2. Select `zero-trust-users`
3. Click **Delete**
4. Type `delete` to confirm

### 5. Delete Verified Access Instance

1. Verified Access Console → **Instances**
2. Select `production-verified-access`
3. Click **Delete**

### 6. Delete Internal ALB

1. EC2 Console → **Load Balancers**
2. Select `internal-nginx-alb`
3. Click **Delete**
4. Confirm

### 7. Delete Target Group

1. EC2 Console → **Target Groups**
2. Select `nginx-targets`
3. Click **Delete**

### 8. Terminate EC2 Instances

1. EC2 Console → **Instances**
2. Select `nginx-server-1`, `nginx-server-2`
3. Click **Instance state** → **Terminate instance**
4. Confirm

### 9. Delete Security Groups

1. VPC Console → **Security Groups**
2. Delete: `verified-access-sg`, `internal-alb-sg`, `nginx-servers-sg`

### 10. Delete VPC

1. VPC Console → **Your VPCs**
2. Select `zero-trust-demo-vpc`
3. Click **Actions** → **Delete VPC**
4. Confirm

---

## Summary

### What You Learned

| Concept | Key Point |
|---------|-----------|
| **Zero Trust** | မည်သူ့ကိုမျှ ယုံကြည်ခြင်းမပြု |
| **Verified Access** | AWS Zero Trust service |
| **Cedar Policy** | Policy language for access control |
| **Trust Providers** | Identity + Device verification |

### Key Components

| Component | Function |
|-----------|----------|
| **Verified Access Instance** | Main container |
| **Trust Provider** | User/Device verification |
| **Group** | Policy container |
| **Endpoint** | Application connection |

### Next Steps

- ✅ Add more users to Cognito User Pool
- ✅ Implement complex Cedar policies with email domains
- ✅ Add Device Trust Provider (CrowdStrike, Jamf)
- ✅ Enable detailed logging
- ✅ Set up CloudWatch alarms
- 🔜 Later: Migrate to Okta/Azure AD for production

---

## Resources

| Resource | URL |
|----------|-----|
| AWS Verified Access Docs | https://docs.aws.amazon.com/verified-access/ |
| Cedar Policy Language | https://docs.cedarpolicy.com/ |
| Zero Trust on AWS | https://aws.amazon.com/security/zero-trust/ |
| Youtube Guide | https://www.youtube.com/watch?v=H9YqD3gloME |

---

**Happy Learning! 🚀**

Remember: Zero Trust = "မည်သူ့ကိုမျှ ယုံကြည်ခြင်းမပြု"
