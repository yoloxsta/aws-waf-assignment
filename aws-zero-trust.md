# AWS Verified Access နှင့် Zero Trust Architecture ကို အကောင်အထည်ဖော်ခြင်း

## 📋 မာတိကာ

- [ဘာလဲ။ (What)](#ဘာလဲ-what)
- [ဘာလောက်အရေးကြီးသလဲ။ (Why)](#ဘာလောက်အရေးကြီးသလဲ-why)
- [အသေးစိတ်ဖော်ပြချက် (How)](#အသေးစိတ်ဖော်ပြချက်-how)
  - [AWS Verified Access အခြေခံအယူအဆများ](#aws-verified-access-အခြေခံအယူအဆများ)
  - [Cedar Policy Language](#cedar-policy-language)
  - [အကောင်အထည်ဖော်ခြင်း အဆင့်များ](#အကောင်အထည်ဖော်ခြင်း-အဆင့်များ)
  - [Architecture Diagram များ](#architecture-diagram-များ)
- [EC2 ပေါ်တွင် Nginx Deploy ခြင်းနှင့် Internal ALB ဖြင့် Expose လုပ်ခြင်း](#ec2-ပေါ်တွင်-nginx-deploy-ခြင်းနှင့်-internal-alb-ဖြင့်-expose-လုပ်ခြင်း)
- [အကောင်းဆုံး လုပ်ထုံးလုပ်နည်းများ](#အကောင်းဆုံး-လုပ်ထုံးလုပ်နည်းများ)
- [အသုံးများသော ပြဿနာများနှင့် ဖြေရှင်းချက်များ](#အသုံးများသော-ပြဿနာများနှင့်-ဖြေရှင်းချက်များ)

---

## ဘာလဲ။ (What)

### Zero Trust Architecture ဆိုတာဘာလဲ။

**Zero Trust Architecture** ဆိုတာ ကွန်ရက် 보안 မော်ဒယ်အသစ်တစ်ခုဖြစ်ပါတယ်။ ရိုးရိုးရှင်းရှင်းပြောရရင်:

> **"မည်သူ့ကိုမျှ ယုံကြည်ခြင်းမပြု၊ အားလုံးကို စစ်ဆေးပါ"**

ရိုးရိုးရှင်းရှင်း VPN သုံးတဲ့ ရိုးရိုးစနစ်တွေမှာ Company Network ထဲဝင်ရင် အားလုံးကို ယုံကြည်ပါတယ်။ ဒါပေမဲ့ ဒီနည်းက အန္တရာယ်များပါတယ်။ ဘာလို့လဲဆိုတော့:

- 🔓 Phishing attack တစ်ခုဆိုရင် တစ်ယောက်ယောက်ရဲ့ credential ယူလိုက်ရင် တစ်ခုလုံးဝင်သွားပြီ
- 🏢 Office ထဲကနေ ဝင်တယ်ဆိုပြီး ယုံကြည်တဲ့ စနစ်ဟာ ရှေ့ခေတ်မှာ အလုပ်မဖြစ်တော့ပါ
- ☁️ SaaS applications, remote devices, cloud infrastructure တွေကြောင့် network perimeter ဆိုတာ ပျောက်သွားပြီ

### AWS Verified Access ဆိုတာဘာလဲ။

**AWS Verified Access** ဆိုတာ AWS ကပေးထားတဲ့ Zero Trust implementation service တစ်ခုဖြစ်ပါတယ်။ 

အဓိက လုပ်ဆောင်ချက်များ:
- ✅ **Reverse Proxy** အနေနဲ့ အလုပ်လုပ်ပါတယ်
- ✅ **Policy Enforcement Point** အဖြစ် အလုပ်လုပ်ပါတယ်
- ✅ Application ကနေ access control ကို ခွဲထုတ်ထားပါတယ်
- ✅ Developer တွေအတွက် authentication/authorization code ရေးစရာမလိုပါ

---

## ဘာလောက်အရေးကြီးသလဲ။ (Why)

### ရိုးရိုး VPN စနစ်ရဲ့ ပြဿနာများ

| ပြဿနာ | ရှင်းလင်းချက် |
|---------|-------------|
| 🎣 **Phishing Vulnerability** | Username/Password တစ်ခုတည်းနဲ့ တစ်ခုလုံးဝင်နိုင်တယ် |
| 🔧 **Operational Overhead** | Firewall rules နှင့် VPN access lists စီမံခန့်ခွဲရတာ ခက်ခဲတယ် |
| 📱 **Remote Work Challenge** | Remote devices တွေက အမြဲတမ်း လုံခြုံမှုမရှိပါ |
| 🏢 **Perimeter Illusion** | Company network ထဲမှာ ယုံကြည်ထားတဲ့ ယုံကြည်ချက်ဟာ မှားယွင်းတယ် |

### Zero Trust နဲ့ AWS Verified Access သုံးတာ ဘာကောင်းသလဲ

| အကျိုးကျေးဇူး | ရှင်းလင်းချက် |
|-------------|-------------|
| 🔒 **မည်သူ့ကိုမျှ ယုံကြည်ခြင်းမပြု** | အားလုံးကို စစ်ဆေးမှ ဝင်ခွင့်ပေး |
| 🎯 **Least Privilege Access** | လိုအပ်တာလောက်ပဲ ခွင့်ပြု |
| 📊 **Measurable Security** | Policy performance တွေကို တိုင်းတာနိုင် |
| 🔄 **Real-time Response** | Device ပြဿနာရင် ချက်ချင်း access ပိတ် |
| 👤 **Identity-based Access** | User identity အပေါ် အခြေခံ |
| 💻 **Device Posture Check** | Device လုံခြုံမှု စစ်ဆေး |

---

## အသေးစိတ်ဖော်ပြချက် (How)

### AWS Verified Access အခြေခံအယူအဆများ

AWS Verified Access မှာ အဓိက input သုံးခုရှိပါတယ်:

#### 1️⃣ Identity (မည်သူနည်း)

```
Identity Provider (IdP) → OpenID Connect → JWT Token → User Attributes
```

- **Identity Provider**: Okta, Azure AD, Google Workspace စသည်
- **Protocol**: OpenID Connect (OIDC)
- **Token Format**: JSON Web Token (JWT)
- **Attributes**: Group membership, email, department စသည်

#### 2️⃣ Device Posture (Device လုံခြုံသလား)

```
Device Trust Provider (DTP) → Device Health Signals → Compliance Status
```

- **Device Trust Provider**: CrowdStrike, Jamf, Microsoft Intune
- **Check လုပ်တဲ့ အရာများ**:
  - OS patched ဖြစ်နေသလား။
  - Endpoint protection လုပ်နေသလား။
  - Firewall ဖွင့်ထားသလား။
  - Encryption enabled ဖြစ်နေသလား။

#### 3️⃣ Request Context (ဘယ်အချိန်၊ ဘယ်နေရာကနေလဲ)

```
Request → Source IP, Time, Resource → Context Evaluation
```

- **Source IP Address**: ဘယ်နေရာကနေ request လုပ်နေသလဲ
- **Time of Day**: အလုပ်ချိန်အတွင်းလား
- **Resource**: ဘယ် resource ကို တောင်းဆိုနေသလဲ

---

### Cedar Policy Language

AWS Verified Access မှာ **Cedar** ဆိုတဲ့ policy language သုံးပါတယ်။ Cedar ဟာ analyzable ဖြစ်ပြီး safe ဖြစ်ပါတယ်။

#### Cedar Policy Structure

```
permit/forbid (
    principal,  // မည်သူ
    action,     // ဘာလုပ်မည်
    resource    // ဘယ်အရာကို
)
when {
    // Conditions
};
```

#### Policy Example 1: Engineers Group အတွက်

```cedar
permit (
    principal in Group::"engineers",  // Engineers group ကနေ
    action == Action::"access",       // Access action
    resource                          // Any resource
)
when {
    // Device compliant ဖြစ်ရမယ်
    context.device.compliance_status == "compliant"
    // Critical tier application ဖြစ်ရမယ်
    && resource has app_tier && resource.app_tier == "critical"
};
```

#### Policy Example 2: Non-compliant Devices ကို ပိတ်ခြင်း

```cedar
forbid (
    principal,   // မည်သူ့ကိုမဆို
    action,      // မည်သည့် action ကိုမဆို
    resource     // မည်သည့် resource ပေါ်မှာမဆို
)
when {
    // Non-compliant device ကို ပိတ်မယ်
    context.device.compliance_status == "non_compliant"
};
```

#### Cedar Policy Rules

| Rule | ရှင်းလင်းချက် |
|------|-------------|
| `permit` | ခွင့်ပြုချက် ပေးမယ် |
| `forbid` | တားမြစ်မယ် |
| `when` | Condition တပ်မယ် |
| `principal` | မည်သူ |
| `action` | ဘာလုပ်မည် |
| `resource` | ဘယ်အရာကို |
| `context` | Device, request context |

---

### အကောင်အထည်ဖော်ခြင်း အဆင့်များ

#### Step 1: AWS Verified Access Trust Provider များ ပြင်ဆင်ခြင်း

```bash
# Identity Provider ပြင်ဆင်ခြင်း
aws verifiedaccess create-trust-provider \
    --policy-reference-name "OktaIdP" \
    --trust-provider-type "user-identity" \
    --user-identity-provider-config '{
        "OpenIdConnect": {
            "Issuer": "https://your-okta-domain.okta.com",
            "ClientId": "your-client-id"
        }
    }'
```

#### Step 2: Device Trust Provider ပြင်ဆင်ခြင်း

```bash
# Device Trust Provider ပြင်ဆင်ခြင်း
aws verifiedaccess create-trust-provider \
    --policy-reference-name "CrowdStrikeDTP" \
    --trust-provider-type "device" \
    --device-trust-provider-config '{
        "CrowdStrike": {
            "Issuer": "https://api.crowdstrike.com"
        }
    }'
```

#### Step 3: Verified Access Instance ဖန်တီးခြင်း

```bash
# Verified Access Instance ဖန်တီးခြင်း
aws verifiedaccess create-instance \
    --description "Production Verified Access Instance" \
    --tag-specifications 'ResourceType=verifiedaccess-instance,Tags=[{Key=Environment,Value=Production}]'
```

#### Step 4: Verified Access Group ဖန်တီးခြင်း

```bash
# Verified Access Group ဖန်တီးခြင်း
aws verifiedaccess create-group \
    --verified-access-instance-id "vai-1234567890abcdef0" \
    --policy-document '{
        "Version": "v1",
        "Statement": [
            {
                "Effect": "permit",
                "Principal": {
                    "AWS": "*"
                },
                "Action": "access",
                "Resource": "*",
                "Condition": {
                    "StringEquals": {
                        "device.compliance_status": "compliant"
                    }
                }
            }
        ]
    }'
```

#### Step 5: Application ကို Verified Access နဲ့ ချိတ်ဆက်ခြင်း

```bash
# Verified Access Endpoint ဖန်တီးခြင်း
aws verifiedaccess create-endpoint \
    --verified-access-group-id "vag-1234567890abcdef0" \
    --application-domain "app.example.com" \
    --endpoint-type "load-balancer" \
    --load-balancer-options '{
        "Protocol": "https",
        "Port": 443,
        "SubnetIds": ["subnet-12345", "subnet-67890"],
        "LoadBalancerArn": "arn:aws:elasticloadbalancing:region:account:loadbalancer/app/my-alb/1234567890abcdef"
    }'
```

---

### Architecture Diagram များ

#### High-Level Zero Trust Architecture

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                              Zero Trust Architecture                         │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                              │
│  ┌─────────────┐                                                            │
│  │   User      │                                                            │
│  │  (Device)   │                                                            │
│  └──────┬──────┘                                                            │
│         │                                                                    │
│         ▼                                                                    │
│  ┌─────────────────────────────────────────────┐                           │
│  │         AWS Verified Access                 │                           │
│  │  ┌─────────────────────────────────────────┐│                           │
│  │  │         Policy Evaluation               ││                           │
│  │  │  ┌───────────┐ ┌───────────┐ ┌───────┐ ││                           │
│  │  │  │ Identity  │ │  Device   │ │Context│ ││                           │
│  │  │  │   Check   │ │  Posture  │ │ Check │ ││                           │
│  │  │  └───────────┘ └───────────┘ └───────┘ ││                           │
│  │  └─────────────────────────────────────────┘│                           │
│  └─────────────────┬───────────────────────────┘                           │
│                    │                                                         │
│         ┌──────────┴──────────┐                                              │
│         │                     │                                              │
│         ▼                     ▼                                              │
│  ┌─────────────┐       ┌─────────────┐                                      │
│  │ Application │       │ Application │                                      │
│  │     #1      │       │     #2      │                                      │
│  └─────────────┘       └─────────────┘                                      │
│                                                                              │
└─────────────────────────────────────────────────────────────────────────────┘
```

#### AWS Verified Access Flow

```
User Request → Verified Access → Policy Evaluation → Access Decision
                     │
                     ├── 1. Identity Check (IdP)
                     ├── 2. Device Check (DTP)
                     └── 3. Context Check (Time, IP, etc.)
```

#### Continuous Trust Lifecycle

```
┌─────────────────────────────────────────────────────────────────┐
│                  Continuous Zero Trust Lifecycle                 │
│                                                                  │
│   ┌──────────┐     ┌──────────┐     ┌──────────┐               │
│   │  Define  │────▶│  Deploy  │────▶│  Monitor │               │
│   │ Policies │     │ Policies │     │ Policies │               │
│   └──────────┘     └──────────┘     └──────────┘               │
│        ▲                                  │                      │
│        │                                  ▼                      │
│   ┌──────────┐     ┌──────────┐     ┌──────────┐               │
│   │ Refine   │◀────│  Detect  │◀────│  Alert   │               │
│   │ Policies │     │ Anomalies│     │   Team   │               │
│   └──────────┘     └──────────┘     └──────────┘               │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

---

## EC2 ပေါ်တွင် Nginx Deploy ခြင်းနှင့် Internal ALB ဖြင့် Expose လုပ်ခြင်း

### Architecture Overview

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                    Nginx on EC2 + Internal ALB Architecture                  │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                              │
│   ┌────────────────────────────────────────────────────────────────────┐    │
│   │                         AWS VPC (10.0.0.0/16)                      │    │
│   │                                                                     │    │
│   │   ┌─────────────────────────────────────────────────────────────┐  │    │
│   │   │              Private Subnet (10.0.2.0/24)                   │  │    │
│   │   │                                                              │  │    │
│   │   │    ┌─────────────────────────────────────────────────────┐  │  │    │
│   │   │    │              Internal Application Load Balancer      │  │  │    │
│   │   │    │                                                     │  │  │    │
│   │   │    │    ┌───────────┐         ┌───────────┐             │  │  │    │
│   │   │    │    │  Target   │         │  Target   │             │  │  │    │
│   │   │    │    │  Group 1  │         │  Group 2  │             │  │  │    │
│   │   │    │    └─────┬─────┘         └─────┬─────┘             │  │  │    │
│   │   │    └──────────┼─────────────────────┼───────────────────┘  │  │    │
│   │   │               │                     │                       │  │    │
│   │   │               ▼                     ▼                       │  │    │
│   │   │    ┌──────────────┐       ┌──────────────┐                 │  │    │
│   │   │    │   EC2 #1     │       │   EC2 #2     │                 │  │    │
│   │   │    │  ┌────────┐  │       │  ┌────────┐  │                 │  │    │
│   │   │    │  │ Nginx  │  │       │  │ Nginx  │  │                 │  │    │
│   │   │    │  │ :80    │  │       │  │ :80    │  │                 │  │    │
│   │   │    │  └────────┘  │       │  └────────┘  │                 │  │    │
│   │   │    │              │       │              │                 │  │    │
│   │   │    │ 10.0.2.10    │       │ 10.0.2.11    │                 │  │    │
│   │   │    └──────────────┘       └──────────────┘                 │  │    │
│   │   │                                                              │  │    │
│   │   └──────────────────────────────────────────────────────────────┘  │    │
│   │                                                                      │    │
│   │   ┌─────────────────────────────────────────────────────────────┐   │    │
│   │   │         AWS Verified Access (Optional Integration)          │   │    │
│   │   │                                                              │   │    │
│   │   │    ┌──────────────┐         ┌──────────────┐                │   │    │
│   │   │    │   Internal   │◀────────│   Verified   │                │   │    │
│   │   │    │      ALB     │         │   Access     │                │   │    │
│   │   │    └──────────────┘         └──────────────┘                │   │    │
│   │   │                                                              │   │    │
│   │   └──────────────────────────────────────────────────────────────┘   │    │
│   │                                                                      │    │
│   └──────────────────────────────────────────────────────────────────────┘    │
│                                                                              │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

### Step-by-Step Implementation

#### Step 1: VPC နှင့် Subnets ပြင်ဆင်ခြင်း

```bash
# VPC ဖန်တီးခြင်း
aws ec2 create-vpc \
    --cidr-block 10.0.0.0/16 \
    --tag-specifications 'ResourceType=vpc,Tags=[{Key=Name,Value=ZeroTrust-VPC}]'

# Private Subnet ဖန်တီးခြင်း
aws ec2 create-subnet \
    --vpc-id vpc-xxxxxxxxx \
    --cidr-block 10.0.2.0/24 \
    --tag-specifications 'ResourceType=subnet,Tags=[{Key=Name,Value=Private-Subnet}]'
```

#### Step 2: EC2 Instance ဖန်တီးခြင်း

```bash
# Security Group ဖန်တီးခြင်း
aws ec2 create-security-group \
    --group-name nginx-sg \
    --description "Security Group for Nginx servers" \
    --vpc-id vpc-xxxxxxxxx

# Security Group Rules ထည့်ခြင်း
aws ec2 authorize-security-group-ingress \
    --group-id sg-xxxxxxxxx \
    --protocol tcp \
    --port 80 \
    --source-group sg-alb-internal

# EC2 Instance Launch လုပ်ခြင်း
aws ec2 run-instances \
    --image-id ami-0c55b159cbfafe1f0 \
    --count 2 \
    --instance-type t3.medium \
    --key-name your-key-pair \
    --security-group-ids sg-xxxxxxxxx \
    --subnet-id subnet-xxxxxxxxx \
    --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=Nginx-Server}]'
```

#### Step 3: Nginx Install လုပ်ခြင်း (EC2 ပေါ်တွင်)

```bash
# EC2 instance ထဲဝင်ပြီး အောက်ပါ commands တွေ run ပါ

# System update
sudo yum update -y

# Nginx install
sudo yum install -y nginx

# Nginx service start
sudo systemctl start nginx
sudo systemctl enable nginx

# Nginx status check
sudo systemctl status nginx
```

#### Step 4: Nginx Configuration

```nginx
# /etc/nginx/nginx.conf

user nginx;
worker_processes auto;
error_log /var/log/nginx/error.log;
pid /run/nginx.pid;

events {
    worker_connections 1024;
}

http {
    log_format  main  '$remote_addr - $remote_user [$time_local] "$request" '
                      '$status $body_bytes_sent "$http_referer" '
                      '"$http_user_agent" "$http_x_forwarded_for"';

    access_log  /var/log/nginx/access.log  main;

    sendfile            on;
    tcp_nopush          on;
    tcp_nodelay         on;
    keepalive_timeout   65;
    types_hash_max_size 2048;

    include             /etc/nginx/mime.types;
    default_type        application/octet-stream;

    # Load modular configuration files
    include /etc/nginx/conf.d/*.conf;

    server {
        listen       80 default_server;
        listen       [::]:80 default_server;
        server_name  _;
        root         /usr/share/nginx/html;

        # Load configuration files for the default server block
        include /etc/nginx/default.d/*.conf;

        location / {
            root /usr/share/nginx/html;
            index index.html index.htm;
        }

        # Health check endpoint for ALB
        location /health {
            access_log off;
            return 200 "healthy\n";
            add_header Content-Type text/plain;
        }

        error_page 404 /404.html;
            location = /40x.html {
        }

        error_page 500 502 503 504 /50x.html;
            location = /50x.html {
        }
    }
}
```

```bash
# Nginx configuration test
sudo nginx -t

# Nginx restart
sudo systemctl restart nginx
```

#### Step 5: Internal Application Load Balancer ဖန်တီးခြင်း

```bash
# ALB Security Group ဖန်တီးခြင်း
aws ec2 create-security-group \
    --group-name internal-alb-sg \
    --description "Security Group for Internal ALB" \
    --vpc-id vpc-xxxxxxxxx

# ALB Security Group Rules (Verified Access ကနေ ဝင်ခွင့်)
aws ec2 authorize-security-group-ingress \
    --group-id sg-alb-internal \
    --protocol tcp \
    --port 443 \
    --cidr 10.0.0.0/16

# Internal ALB ဖန်တီးခြင်း
aws elbv2 create-load-balancer \
    --name internal-nginx-alb \
    --type application \
    --subnets subnet-xxxxxxxxx subnet-yyyyyyyyy \
    --security-groups sg-alb-internal \
    --scheme internal \
    --ip-address-type ipv4

# Target Group ဖန်တီးခြင်း
aws elbv2 create-target-group \
    --name nginx-targets \
    --protocol HTTP \
    --port 80 \
    --vpc-id vpc-xxxxxxxxx \
    --health-check-path /health \
    --health-check-interval-seconds 30 \
    --health-check-timeout-seconds 5 \
    --healthy-threshold-count 2 \
    --unhealthy-threshold-count 3

# EC2 Instances တွေကို Target Group ထဲထည့်ခြင်း
aws elbv2 register-targets \
    --target-group-arn arn:aws:elasticloadbalancing:region:account:targetgroup/nginx-targets/1234567890abcdef \
    --targets Id=i-xxxxxxxxx Id=i-yyyyyyyyy

# Listener ဖန်တီးခြင်း
aws elbv2 create-listener \
    --load-balancer-arn arn:aws:elasticloadbalancing:region:account:loadbalancer/app/internal-nginx-alb/1234567890abcdef \
    --protocol HTTP \
    --port 80 \
    --default-actions Type=forward,TargetGroupArn=arn:aws:elasticloadbalancing:region:account:targetgroup/nginx-targets/1234567890abcdef
```

#### Step 6: AWS Verified Access နှင့် Integration (Optional)

```bash
# Verified Access Instance ဖန်တီးခြင်း
aws verifiedaccess create-instance \
    --description "Nginx Internal ALB Verified Access"

# Verified Access Group ဖန်တီးခြင်း
aws verifiedaccess create-group \
    --verified-access-instance-id vai-xxxxxxxxx \
    --policy-document '{
        "Version": "v1",
        "Statement": [
            {
                "Effect": "permit",
                "Principal": {
                    "AWS": "*"
                },
                "Action": "access",
                "Resource": "*",
                "Condition": {
                    "StringEquals": {
                        "device.compliance_status": "compliant"
                    }
                }
            }
        ]
    }'

# Verified Access Endpoint ဖန်တီးခြင်း (Internal ALB နဲ့ ချိတ်ဆက်)
aws verifiedaccess create-endpoint \
    --verified-access-group-id vag-xxxxxxxxx \
    --application-domain "internal-app.example.com" \
    --endpoint-type "load-balancer" \
    --load-balancer-options '{
        "Protocol": "http",
        "Port": 80,
        "SubnetIds": ["subnet-xxxxxxxxx", "subnet-yyyyyyyyy"],
        "LoadBalancerArn": "arn:aws:elasticloadbalancing:region:account:loadbalancer/app/internal-nginx-alb/1234567890abcdef"
    }'
```

---

### Nginx Configuration for Multiple Scenarios

#### Scenario 1: Reverse Proxy for Backend Services

```nginx
# /etc/nginx/conf.d/reverse-proxy.conf

upstream backend_service {
    server 10.0.3.10:8080;
    server 10.0.3.11:8080;
    keepalive 32;
}

server {
    listen 80;
    server_name api.example.com;

    location / {
        proxy_pass http://backend_service;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        
        # Timeouts
        proxy_connect_timeout 60s;
        proxy_send_timeout 60s;
        proxy_read_timeout 60s;
    }

    location /health {
        access_log off;
        return 200 "healthy\n";
        add_header Content-Type text/plain;
    }
}
```

#### Scenario 2: Load Balancing with Health Checks

```nginx
# /etc/nginx/conf.d/load-balancer.conf

upstream web_app {
    least_conn;
    server 10.0.2.10:8080 weight=3;
    server 10.0.2.11:8080 weight=2;
    server 10.0.2.12:8080 backup;
    
    health_check interval=5s fails=3 passes=2;
}

server {
    listen 80;
    server_name app.example.com;

    location / {
        proxy_pass http://web_app;
        proxy_next_upstream error timeout invalid_header http_500 http_502 http_503 http_504;
        proxy_next_upstream_tries 3;
    }
}
```

#### Scenario 3: SSL/TLS Termination (HTTPS)

```nginx
# /etc/nginx/conf.d/ssl.conf

server {
    listen 443 ssl http2;
    server_name secure.example.com;

    ssl_certificate /etc/nginx/ssl/server.crt;
    ssl_certificate_key /etc/nginx/ssl/server.key;
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers HIGH:!aNULL:!MD5;
    ssl_prefer_server_ciphers on;
    ssl_session_cache shared:SSL:10m;
    ssl_session_timeout 10m;

    location / {
        proxy_pass http://internal_service;
        proxy_set_header Host $host;
        proxy_set_header X-Forwarded-Proto https;
    }
}

# HTTP to HTTPS redirect
server {
    listen 80;
    server_name secure.example.com;
    return 301 https://$server_name$request_uri;
}
```

---

### Infrastructure as Code (Terraform)

#### main.tf

```hcl
# Provider Configuration
provider "aws" {
  region = var.aws_region
}

# VPC
module "vpc" {
  source  = "./modules/vpc"
  vpc_cidr = var.vpc_cidr
  environment = var.environment
}

# Security Groups
module "security_groups" {
  source = "./modules/security_groups"
  vpc_id = module.vpc.vpc_id
}

# EC2 Instances
module "ec2" {
  source = "./modules/ec2"
  subnet_ids = module.vpc.private_subnet_ids
  security_group_ids = module.security_groups.nginx_sg_ids
  instance_count = var.instance_count
}

# Internal ALB
module "alb" {
  source = "./modules/alb"
  vpc_id = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnet_ids
  security_group_id = module.security_groups.alb_sg_id
  target_instances = module.ec2.instance_ids
}

# Verified Access (Optional)
module "verified_access" {
  source = "./modules/verified_access"
  alb_dns_name = module.alb.dns_name
  alb_arn = module.alb.arn
  enabled = var.enable_verified_access
}
```

#### variables.tf

```hcl
variable "aws_region" {
  description = "AWS Region"
  type        = string
  default     = "us-east-1"
}

variable "vpc_cidr" {
  description = "VPC CIDR Block"
  type        = string
  default     = "10.0.0.0/16"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "production"
}

variable "instance_count" {
  description = "Number of EC2 instances"
  type        = number
  default     = 2
}

variable "enable_verified_access" {
  description = "Enable AWS Verified Access"
  type        = bool
  default     = true
}
```

---

## အကောင်းဆုံး လုပ်ထုံးလုပ်နည်းများ

### 1. Policy-as-Code

```
┌─────────────────────────────────────────────────────────────────┐
│                    Policy-as-Code Workflow                       │
│                                                                  │
│   ┌──────────┐     ┌──────────┐     ┌──────────┐               │
│   │   Write  │────▶│   Peer   │────▶│   Test   │               │
│   │  Policy  │     │  Review  │     │  Policy  │               │
│   └──────────┘     └──────────┘     └──────────┘               │
│                                           │                      │
│                                           ▼                      │
│   ┌──────────┐     ┌──────────┐     ┌──────────┐               │
│   │  Update  │◀────│  Deploy  │◀────│ Validate │               │
│   │ Policies │     │  Policy  │     │  Policy  │               │
│   └──────────┘     └──────────┘     └──────────┘               │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

**အကောင်အထည်ဖော်ပုံ:**

- ✅ Policy တွေကို version control (Git) မှာ သိမ်းမယ်
- ✅ Mandatory peer review လုပ်မယ်
- ✅ Automated CI/CD pipeline နဲ့ deploy လုပ်မယ်
- ✅ Validation checks တွေ run မယ်

### 2. Default-Deny Policy

```cedar
// Default: အားလုံးကို ပိတ်ပါ
forbid (
    principal,
    action,
    resource
);

// သီးခြား permit လုပ်မယ်
permit (
    principal in Group::"developers",
    action == Action::"access",
    resource
)
when {
    context.device.compliance_status == "compliant"
};
```

### 3. Monitoring နှင့် Alerting

```yaml
# CloudWatch Alarms Configuration
Metrics to Monitor:
  - PolicyEvaluationLatency
  - AccessDeniedCount
  - AccessGrantedCount
  - DeviceNonCompliantCount
  - IdPIntegrationErrors

Alert Thresholds:
  - AccessDeniedCount > 10/min → Critical Alert
  - PolicyEvaluationLatency > 500ms → Warning
  - DeviceNonCompliantCount > 5% → Warning
```

### 4. Policy Ownership

| Policy Type | Owner | Escalation Path |
|-------------|-------|-----------------|
| Application Access | App Team Lead | → Security Team |
| Device Compliance | Security Team | → CISO |
| Identity Provider | Identity Team | → IT Director |

### 5. Automated Remediation

```
Access Denied (Device Non-Compliant)
        │
        ▼
┌───────────────────┐
│  Detect Issue     │
│  (Device Patch    │
│   Outdated)       │
└─────────┬─────────┘
          │
          ▼
┌───────────────────┐
│  Send Notification│
│  to User          │
│  (Email + Slack)  │
└─────────┬─────────┘
          │
          ▼
┌───────────────────┐
│  Provide Self-    │
│  Service Patching │
│  Link             │
└─────────┬─────────┘
          │
          ▼
┌───────────────────┐
│  User Patches     │
│  Device           │
└─────────┬─────────┘
          │
          ▼
┌───────────────────┐
│  Access Restored  │
│  Automatically    │
└───────────────────┘
```

---

## အသုံးများသော ပြဿနာများနှင့် ဖြေရှင်းချက်များ

### ပြဿနာ 1: Policy Misconfiguration

| လက္ခဏာ | ဖြေရှင်းချက် |
|---------|------------|
| Legitimate users ဝင်မရ | Policy ကို review လုပ်ပါ |
| Access denied spike | CloudWatch metrics ကို check လုပ်ပါ |
| Application inaccessible | Policy evaluation logs ကို စစ်ပါ |

**ဖြေရှင်းချက်:**

```bash
# Policy evaluation logs ကို ကြည့်ပါ
aws logs filter-log-events \
    --log-group-name /aws/verifiedaccess/policy-evaluation \
    --filter-pattern "AccessDenied"

# Current policies ကို check လုပ်ပါ
aws verifiedaccess get-policy \
    --policy-store-id pso-xxxxxxxxx
```

### ပြဿနာ 2: Integration Drift

| လက္ခဏာ | ဖြေရှင်းချက် |
|---------|------------|
| IdP schema ပြောင်းသွား | New attributes ကို map လုပ်ပါ |
| DTP agent update | New posture attributes ကို check လုပ်ပါ |
| Policies silent break | Integration tests တပ်ပါ |

**ကာကွယ်ချက်:**

```yaml
# Integration Test Configuration
tests:
  - name: "IdP Integration Test"
    frequency: "hourly"
    check:
      - User authentication flow
      - JWT token validation
      - Group membership extraction

  - name: "DTP Integration Test"
    frequency: "every 5 minutes"
    check:
      - Device compliance status
      - Posture attributes
      - Signal freshness
```

### ပြဿနာ 3: Policy Sprawl

| လက္ခဏာ | ဖြေရှင်းချက် |
|---------|------------|
| Policies များလွန်း | Unused policies ကို ဖျက်ပါ |
| Conflicting rules | Policy hierarchy တပ်ပါ |
| Unclear ownership | Owner field ထည့်ပါ |

**ဖြေရှင်းချက်:**

```bash
# Policy usage report ထုတ်ပါ
aws verifiedaccess list-policies \
    --policy-store-id pso-xxxxxxxxx \
    --output json | jq '.policies[] | select(.hitCount == 0)'

# Unused policies ကို archive လုပ်ပါ
aws verifiedaccess archive-policy \
    --policy-id policy-xxxxxxxxx
```

### ပြဿနာ 4: Nginx 502 Bad Gateway

| လက္ခဏာ | ဖြေရှင်းချက် |
|---------|------------|
| Backend service down | EC2 health check ကို စစ်ပါ |
| ALB target unhealthy | Target group settings ကို check လုပ်ပါ |
| Timeout issues | Nginx timeout settings တိုးပါ |

**ဖြေရှင်းချက်:**

```nginx
# Timeout settings တိုးပါ
proxy_connect_timeout 300;
proxy_send_timeout 300;
proxy_read_timeout 300;
send_timeout 300;
```

### ပြဿနာ 5: Internal ALB Access Issues

| လက္ခဏာ | ဖြေရှင်းချက် |
|---------|------------|
| DNS resolution fail | Private hosted zone စစ်ပါ |
| Connection refused | Security group rules စစ်ပါ |
| Timeout | Route table settings စစ်ပါ |

**Diagnostic Commands:**

```bash
# ALB health check
aws elbv2 describe-target-health \
    --target-group-arn arn:aws:elasticloadbalancing:region:account:targetgroup/nginx-targets/1234567890abcdef

# DNS resolution test
nslookup internal-nginx-alb-123456.us-east-1.elb.amazonaws.com

# Security group rules check
aws ec2 describe-security-groups \
    --group-ids sg-xxxxxxxxx
```

---

## Summary

### Zero Trust Architecture ဆိုတာ

| Aspect | Description |
|--------|-------------|
| **Concept** | မည်သူ့ကိုမျှ ယုံကြည်ခြင်းမပြု၊ အားလုံးကို စစ်ဆေးပါ |
| **Goal** | Attack surface ကို လျှော့ချပြီး minor compromises တွေ major failures မဖြစ်အောင် ကာကွယ်ပါ |
| **Implementation** | AWS Verified Access + Cedar Policies |

### AWS Verified Access Components

| Component | Function |
|-----------|----------|
| **Identity Provider** | User identity စစ်ဆေးပါတယ် |
| **Device Trust Provider** | Device health စစ်ဆေးပါတယ် |
| **Request Context** | Access context စစ်ဆေးပါတယ် |
| **Cedar Policies** | Access rules သတ်မှတ်ပါတယ် |

### Key Takeaways

1. 📊 **Measure everything** - Policy performance တိုင်းတာပါ
2. 🔄 **Continuous monitoring** - Real-time alerting တပ်ပါ
3. 📝 **Policy-as-code** - Version control နဲ့ CI/CD pipeline သုံးပါ
4. 👤 **Clear ownership** - ပြဿနာဖြစ်ရင် ဘယ်သူက တာဝန်ယူမလဲ ရှင်းပါ
5. 🤖 **Automate remediation** - Manual work လျှော့ချပါ

---

## Resources

### AWS Documentation
- [AWS Verified Access Documentation](https://docs.aws.amazon.com/verified-access/)
- [Cedar Policy Language Guide](https://docs.cedarpolicy.com/)
- [Zero Trust Architecture on AWS](https://aws.amazon.com/security/zero-trust/)

### Related Articles
- Deep Observability with eBPF: Kernel-Level Telemetry and Zero-Overhead Security for Amazon EKS
- Zero-Trust Service Meshes on EKS: Architecting SPIFFE/SPIRE for Dynamic Workload Identity and mTLS
- Building a Global Corporate Network with AWS Cloud WAN

---

**Author:** Naeem ul Haq (Original Article)  
**Translation & Extended Documentation:** AWS Verified Access Team  
**Last Updated:** December 2026
---

## Internal ALB ကို AWS Verified Access ဖြင့် External Access ပေးခြင်း

### Overview

Internal ALB ကို Internet ကနေ ဝင်ရောက်ခွင့်ပေးချင်ရင် AWS Verified Access က အသင့်တော်ဆုံး နည်းလမ်းဖြစ်ပါတယ်။ VPN မသုံးပဲ Zero Trust နည်းနဲ့ လုံခြုံစွာ ဝင်ခွင့်ပေးနိုင်ပါတယ်။

### Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────────────────────┐
│            Internal ALB + AWS Verified Access Architecture                       │
├─────────────────────────────────────────────────────────────────────────────────┤
│                                                                                  │
│   Internet                                                                       │
│       │                                                                          │
│       ▼                                                                          │
│   ┌─────────────────────────────────────────────────────────────────────┐       │
│   │                    AWS Cloud                                         │       │
│   │                                                                     │       │
│   │   ┌─────────────────────────────────────────────────────────────┐   │       │
│   │   │                AWS Verified Access                          │   │       │
│   │   │                                                             │   │       │
│   │   │   ┌─────────────────────────────────────────────────────┐   │   │       │
│   │   │   │            Policy Enforcement Point                  │   │   │       │
│   │   │   │                                                      │   │   │       │
│   │   │   │  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐  │   │   │       │
│   │   │   │  │  Identity   │  │   Device    │  │   Context   │  │   │   │       │
│   │   │   │  │   Check     │  │   Posture   │  │   Check     │  │   │   │       │
│   │   │   │  │             │  │             │  │             │  │   │   │       │
│   │   │   │  │  - Okta     │  │  - CrowdStr │  │  - IP/Time  │  │   │   │       │
│   │   │   │  │  - Azure AD │  │  - Jamf     │  │  - Location │  │   │   │       │
│   │   │   │  │  - Google   │  │  - Intune   │  │             │  │   │   │       │
│   │   │   │  └─────────────┘  └─────────────┘  └─────────────┘  │   │   │       │
│   │   │   │                                                      │   │   │       │
│   │   │   │              ✓ All checks passed                     │   │   │       │
│   │   │   │                      │                               │   │   │       │
│   │   │   └──────────────────────┼───────────────────────────────┘   │   │       │
│   │   │                          │                                   │   │       │
│   │   │                          ▼                                   │   │       │
│   │   │   ┌──────────────────────────────────────────────────────┐   │   │       │
│   │   │   │           Verified Access Endpoint                    │   │   │       │
│   │   │   │                                                      │   │   │       │
│   │   │   │    Application Domain: app.company.com               │   │   │       │
│   │   │   │    Endpoint Type: Load Balancer                      │   │   │       │
│   │   │   │                                                      │   │   │       │
│   │   │   └──────────────────────┬───────────────────────────────┘   │   │       │
│   │   │                          │                                   │   │       │
│   │   └──────────────────────────┼───────────────────────────────────┘   │       │
│   │                              │                                       │       │
│   │                              ▼                                       │       │
│   │   ┌─────────────────────────────────────────────────────────────┐   │       │
│   │   │                     VPC (Private)                           │   │       │
│   │   │                                                             │   │       │
│   │   │   ┌──────────────────────────────────────────────────────┐  │   │       │
│   │   │   │              Internal Application Load Balancer       │  │   │       │
│   │   │   │                                                      │  │   │       │
│   │   │   │    DNS: internal-nginx-alb-xxx.region.elb.amazonaws  │  │   │       │
│   │   │   │    Scheme: internal                                  │  │   │       │
│   │   │   │                                                      │  │   │       │
│   │   │   │    ┌─────────────┐         ┌─────────────┐           │  │   │       │
│   │   │   │    │  Target 1   │         │  Target 2   │           │  │   │       │
│   │   │   │    │  (Port 80)  │         │  (Port 80)  │           │  │   │       │
│   │   │   │    └──────┬──────┘         └──────┬──────┘           │  │   │       │
│   │   │   └───────────┼───────────────────────┼──────────────────┘  │   │       │
│   │   │               │                       │                      │   │       │
│   │   │               ▼                       ▼                      │   │       │
│   │   │    ┌──────────────────┐     ┌──────────────────┐            │   │       │
│   │   │    │   EC2 Instance   │     │   EC2 Instance   │            │   │       │
│   │   │    │   ┌───────────┐  │     │   ┌───────────┐  │            │   │       │
│   │   │    │   │   Nginx   │  │     │   │   Nginx   │  │            │   │       │
│   │   │    │   │  (Port 80)│  │     │   │  (Port 80)│  │            │   │       │
│   │   │    │   └───────────┘  │     │   └───────────┘  │            │   │       │
│   │   │    │                  │     │                  │            │   │       │
│   │   │    │  10.0.2.10       │     │  10.0.2.11       │            │   │       │
│   │   │    └──────────────────┘     └──────────────────┘            │   │       │
│   │   │                                                             │   │       │
│   │   └─────────────────────────────────────────────────────────────┘   │       │
│   │                                                                     │       │
│   └─────────────────────────────────────────────────────────────────────┘       │
│                                                                                  │
└─────────────────────────────────────────────────────────────────────────────────┘
```

### Access Flow

```
User (External) → AWS Verified Access → Policy Evaluation → Internal ALB → Nginx

Flow Details:
1. User navigates to app.company.com
2. Verified Access intercepts request
3. Policy evaluation:
   ├── Identity Check (Is user authenticated via IdP?)
   ├── Device Check (Is device compliant?)
   └── Context Check (Is IP/Time allowed?)
4. If all checks pass → Forward to Internal ALB
5. If any check fails → Access Denied
```

---

### Step-by-Step Implementation Guide

#### Step 1: Internal ALB ပြင်ဆင်ခြင်း

```bash
# Internal ALB ဖန်တီးခြင်း
aws elbv2 create-load-balancer \
    --name internal-nginx-alb \
    --type application \
    --subnets subnet-private-1a subnet-private-1b \
    --security-groups sg-internal-alb \
    --scheme internal \
    --ip-address-type ipv4

# Target Group ဖန်တီးခြင်း
aws elbv2 create-target-group \
    --name nginx-internal-targets \
    --protocol HTTP \
    --port 80 \
    --vpc-id vpc-xxxxxxxxx \
    --health-check-path /health \
    --health-check-interval-seconds 30 \
    --health-check-timeout-seconds 5 \
    --healthy-threshold-count 2 \
    --unhealthy-threshold-count 3

# EC2 instances တွေကို register လုပ်ခြင်း
aws elbv2 register-targets \
    --target-group-arn arn:aws:elasticloadbalancing:region:account:targetgroup/nginx-internal-targets/xxx \
    --targets Id=i-ec2-1 Id=i-ec2-2

# Listener ဖန်တီးခြင်း
aws elbv2 create-listener \
    --load-balancer-arn arn:aws:elasticloadbalancing:region:account:loadbalancer/app/internal-nginx-alb/xxx \
    --protocol HTTP \
    --port 80 \
    --default-actions Type=forward,TargetGroupArn=arn:aws:elasticloadbalancing:region:account:targetgroup/nginx-internal-targets/xxx
```

#### Step 2: AWS Verified Access Trust Providers ပြင်ဆင်ခြင်း

```bash
# Identity Trust Provider (Okta Example)
aws verifiedaccess create-trust-provider \
    --policy-reference-name "CorporateIdP" \
    --trust-provider-type user-identity \
    --user-identity-provider-config '{
        "OpenIdConnect": {
            "Issuer": "https://company.okta.com",
            "ClientId": "your-client-id",
            "ClientSecret": "your-client-secret"
        }
    }' \
    --description "Corporate Identity Provider"

# Device Trust Provider (CrowdStrike Example)
aws verifiedaccess create-trust-provider \
    --policy-reference-name "CrowdStrikeDTP" \
    --trust-provider-type device \
    --device-trust-provider-config '{
        "CrowdStrike": {
            "Issuer": "https://api.crowdstrike.com",
            "ClientId": "your-crowdstrike-client-id",
            "ClientSecret": "your-crowdstrike-secret"
        }
    }' \
    --description "CrowdStrike Device Trust Provider"
```

#### Step 3: Verified Access Instance ဖန်တီးခြင်း

```bash
# Verified Access Instance ဖန်တီးခြင်း
aws verifiedaccess create-instance \
    --description "Production Zero Trust Access" \
    --tag-specifications 'ResourceType=verifiedaccess-instance,Tags=[{Key=Environment,Value=Production},{Key=Owner,Value=SecurityTeam}]'

# Output:
# {
#     "InstanceId": "vai-0123456789abcdef0",
#     ...
# }
```

#### Step 4: Verified Access Group ဖန်တီးခြင်း (Policy Definition)

```bash
# Verified Access Group ဖန်တီးခြင်း
aws verifiedaccess create-group \
    --verified-access-instance-id vai-0123456789abcdef0 \
    --policy-document '{
        "Version": "v1",
        "Statement": [
            {
                "Effect": "permit",
                "Principal": {
                    "AWS": "*"
                },
                "Action": "access",
                "Resource": "*",
                "Condition": {
                    "StringEquals": {
                        "idp:groups": "[\"engineers\", \"developers\", \"admins\"]"
                    },
                    "StringEqualsIgnoreCase": {
                        "device:compliance_status": "compliant"
                    }
                }
            },
            {
                "Effect": "forbid",
                "Principal": {
                    "AWS": "*"
                },
                "Action": "*",
                "Resource": "*",
                "Condition": {
                    "StringEquals": {
                        "device:compliance_status": "non_compliant"
                    }
                }
            }
        ]
    }' \
    --description "Internal Applications Access Group"

# Output:
# {
#     "GroupId": "vag-0123456789abcdef0",
#     ...
# }
```

#### Step 5: Verified Access Endpoint ဖန်တီးခြင်း (Internal ALB နဲ့ ချိတ်ဆက်ခြင်း)

```bash
# Verified Access Endpoint ဖန်တီးခြင်း
aws verifiedaccess create-endpoint \
    --verified-access-group-id vag-0123456789abcdef0 \
    --application-domain "internal-app.company.com" \
    --endpoint-type load-balancer \
    --load-balancer-options '{
        "Protocol": "http",
        "Port": 80,
        "SubnetIds": ["subnet-public-1a", "subnet-public-1b"],
        "LoadBalancerArn": "arn:aws:elasticloadbalancing:region:account:loadbalancer/app/internal-nginx-alb/xxx"
    }' \
    --description "Internal Nginx Application via Verified Access" \
    --tag-specifications 'ResourceType=verifiedaccess-endpoint,Tags=[{Key=Application,Value=Nginx},{Key=Environment,Value=Production}]'

# Output:
# {
#     "EndpointId": "vae-0123456789abcdef0",
#     "ApplicationDomain": "internal-app.company.com",
#     "EndpointDomain": "vae-xxx.region.verified-access.amazonaws.com",
#     ...
# }
```

#### Step 6: DNS Configuration (Route 53)

```bash
# Route 53 Hosted Zone ဖန်တီးခြင်း (မရှိရင်)
aws route53 create-hosted-zone \
    --name "company.com" \
    --caller-reference "$(date +%s)"

# DNS Record ဖန်တီးခြင်း (Verified Access Endpoint ကို point လုပ်)
aws route53 change-resource-record-sets \
    --hosted-zone-id Z1234567890ABC \
    --change-batch '{
        "Changes": [{
            "Action": "CREATE",
            "ResourceRecordSet": {
                "Name": "internal-app.company.com",
                "Type": "CNAME",
                "TTL": 300,
                "ResourceRecords": [{
                    "Value": "vae-xxx.region.verified-access.amazonaws.com"
                }]
            }
        }]
    }'
```

---

### Cedar Policy Examples for Internal ALB Access

#### Example 1: Engineers Only Access

```cedar
// Engineers group members only, device must be compliant
permit (
    principal in Group::"engineers",
    action == Action::"access",
    resource
)
when {
    context.device.compliance_status == "compliant"
    && context.device.os_version >= "Windows 10.0.19041"
};

// Always deny non-compliant devices
forbid (
    principal,
    action,
    resource
)
when {
    context.device.compliance_status == "non_compliant"
};
```

#### Example 2: Time-Based Access (Business Hours Only)

```cedar
// Allow access only during business hours (9 AM - 6 PM UTC)
permit (
    principal in Group::"employees",
    action == Action::"access",
    resource
)
when {
    context.device.compliance_status == "compliant"
    && context.current_time.hour >= 9
    && context.current_time.hour < 18
};

// Deny access outside business hours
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

#### Example 3: Location-Based Access

```cedar
// Allow access from specific countries only
permit (
    principal in Group::"employees",
    action == Action::"access",
    resource
)
when {
    context.device.compliance_status == "compliant"
    && context.request.country in ["US", "UK", "SG", "JP"]
};

// Deny access from restricted countries
forbid (
    principal,
    action,
    resource
)
when {
    context.request.country in ["CN", "RU", "IR", "KP"]
};
```

#### Example 4: Application-Specific Access

```cedar
// Developers can access development environment
permit (
    principal in Group::"developers",
    action == Action::"access",
    resource == Resource::"dev-internal-app"
)
when {
    context.device.compliance_status == "compliant"
};

// Only admins can access production
permit (
    principal in Group::"admins",
    action == Action::"access",
    resource == Resource::"prod-internal-app"
)
when {
    context.device.compliance_status == "compliant"
    && context.device.has_mfa == true
};
```

---

### Security Groups Configuration

#### Verified Access Security Group

```json
{
    "Description": "Security Group for AWS Verified Access",
    "GroupName": "verified-access-sg",
    "VpcId": "vpc-xxxxxxxxx",
    "InboundRules": [
        {
            "Description": "Allow HTTPS from internet",
            "IpProtocol": "tcp",
            "FromPort": 443,
            "ToPort": 443,
            "CidrIp": "0.0.0.0/0"
        }
    ],
    "OutboundRules": [
        {
            "Description": "Allow traffic to Internal ALB",
            "IpProtocol": "tcp",
            "FromPort": 80,
            "ToPort": 80,
            "DestinationSecurityGroupId": "sg-internal-alb"
        }
    ]
}
```

#### Internal ALB Security Group

```json
{
    "Description": "Security Group for Internal ALB",
    "GroupName": "internal-alb-sg",
    "VpcId": "vpc-xxxxxxxxx",
    "InboundRules": [
        {
            "Description": "Allow traffic from Verified Access only",
            "IpProtocol": "tcp",
            "FromPort": 80,
            "ToPort": 80,
            "SourceSecurityGroupId": "sg-verified-access"
        }
    ],
    "OutboundRules": [
        {
            "Description": "Allow traffic to EC2 instances",
            "IpProtocol": "tcp",
            "FromPort": 80,
            "ToPort": 80,
            "DestinationSecurityGroupId": "sg-nginx-servers"
        }
    ]
}
```

#### Nginx EC2 Security Group

```json
{
    "Description": "Security Group for Nginx EC2 instances",
    "GroupName": "nginx-servers-sg",
    "VpcId": "vpc-xxxxxxxxx",
    "InboundRules": [
        {
            "Description": "Allow traffic from Internal ALB only",
            "IpProtocol": "tcp",
            "FromPort": 80,
            "ToPort": 80,
            "SourceSecurityGroupId": "sg-internal-alb"
        },
        {
            "Description": "SSH from bastion host",
            "IpProtocol": "tcp",
            "FromPort": 22,
            "ToPort": 22,
            "SourceSecurityGroupId": "sg-bastion"
        }
    ],
    "OutboundRules": [
        {
            "Description": "Allow all outbound traffic",
            "IpProtocol": "-1",
            "CidrIp": "0.0.0.0/0"
        }
    ]
}
```

---

### Complete Terraform Configuration

#### verified-access-internal-alb.tf

```hcl
# ============================================================
# AWS Verified Access - Internal ALB External Access
# ============================================================

# ------------------------------------------------------------
# Variables
# ------------------------------------------------------------

variable "aws_region" {
  description = "AWS Region"
  type        = string
  default     = "us-east-1"
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnet IDs for Internal ALB"
  type        = list(string)
}

variable "public_subnet_ids" {
  description = "Public subnet IDs for Verified Access endpoints"
  type        = list(string)
}

variable "application_domain" {
  description = "Application domain for Verified Access"
  type        = string
  default     = "internal-app.company.com"
}

variable "idp_issuer" {
  description = "Identity Provider issuer URL"
  type        = string
  default     = "https://company.okta.com"
}

variable "idp_client_id" {
  description = "Identity Provider client ID"
  type        = string
  sensitive   = true
}

variable "idp_client_secret" {
  description = "Identity Provider client secret"
  type        = string
  sensitive   = true
}

variable "ec2_instance_ids" {
  description = "EC2 instance IDs to register with ALB"
  type        = list(string)
}

# ------------------------------------------------------------
# Security Groups
# ------------------------------------------------------------

# Security Group for Verified Access
resource "aws_security_group" "verified_access" {
  name        = "verified-access-sg"
  description = "Security group for AWS Verified Access"
  vpc_id      = var.vpc_id

  ingress {
    description = "HTTPS from internet"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description      = "Traffic to Internal ALB"
    from_port        = 80
    to_port          = 80
    protocol         = "tcp"
    security_groups  = [aws_security_group.internal_alb.id]
  }

  tags = {
    Name        = "verified-access-sg"
    Environment = "production"
  }
}

# Security Group for Internal ALB
resource "aws_security_group" "internal_alb" {
  name        = "internal-alb-sg"
  description = "Security group for Internal ALB"
  vpc_id      = var.vpc_id

  ingress {
    description     = "Traffic from Verified Access"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.verified_access.id]
  }

  egress {
    description      = "Traffic to Nginx servers"
    from_port        = 80
    to_port          = 80
    protocol         = "tcp"
    security_groups  = [aws_security_group.nginx_servers.id]
  }

  tags = {
    Name        = "internal-alb-sg"
    Environment = "production"
  }
}

# Security Group for Nginx servers
resource "aws_security_group" "nginx_servers" {
  name        = "nginx-servers-sg"
  description = "Security group for Nginx EC2 instances"
  vpc_id      = var.vpc_id

  ingress {
    description     = "HTTP from Internal ALB"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.internal_alb.id]
  }

  ingress {
    description     = "SSH from Bastion"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [var.bastion_sg_id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "nginx-servers-sg"
    Environment = "production"
  }
}

# ------------------------------------------------------------
# Internal Application Load Balancer
# ------------------------------------------------------------

resource "aws_lb" "internal" {
  name               = "internal-nginx-alb"
  internal           = true
  load_balancer_type = "application"
  security_groups    = [aws_security_group.internal_alb.id]
  subnets            = var.private_subnet_ids

  tags = {
    Name        = "internal-nginx-alb"
    Environment = "production"
  }
}

resource "aws_lb_target_group" "nginx" {
  name     = "nginx-targets"
  port     = 80
  protocol = "HTTP"
  vpc_id   = var.vpc_id

  health_check {
    path                = "/health"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }
}

resource "aws_lb_target_group_attachment" "nginx" {
  count            = length(var.ec2_instance_ids)
  target_group_arn = aws_lb_target_group.nginx.arn
  target_id        = var.ec2_instance_ids[count.index]
  port             = 80
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.internal.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.nginx.arn
  }
}

# ------------------------------------------------------------
# AWS Verified Access
# ------------------------------------------------------------

# Identity Trust Provider
resource "aws_verifiedaccess_trust_provider" "idp" {
  policy_reference_name    = "CorporateIdP"
  trust_provider_type      = "user-identity"
  description              = "Corporate Identity Provider"

  user_identity_provider_config {
    open_id_connect {
      issuer       = var.idp_issuer
      client_id    = var.idp_client_id
      client_secret = var.idp_client_secret
    }
  }

  tags = {
    Name        = "corporate-idp"
    Environment = "production"
  }
}

# Device Trust Provider (optional)
resource "aws_verifiedaccess_trust_provider" "device" {
  count                   = var.enable_device_trust ? 1 : 0
  policy_reference_name   = "CrowdStrikeDTP"
  trust_provider_type     = "device"
  description             = "CrowdStrike Device Trust Provider"

  device_trust_provider_config {
    crowdstrike {
      issuer = "https://api.crowdstrike.com"
    }
  }

  tags = {
    Name        = "crowdstrike-dtp"
    Environment = "production"
  }
}

# Verified Access Instance
resource "aws_verifiedaccess_instance" "main" {
  description = "Production Zero Trust Access"

  tags = {
    Name        = "production-verified-access"
    Environment = "production"
  }
}

# Verified Access Trust Provider Attachment
resource "aws_verifiedaccess_instance_trust_provider_attachment" "idp" {
  verified_access_instance_id  = aws_verifiedaccess_instance.main.id
  verified_access_trust_provider_id = aws_verifiedaccess_trust_provider.idp.id
}

resource "aws_verifiedaccess_instance_trust_provider_attachment" "device" {
  count = var.enable_device_trust ? 1 : 0
  verified_access_instance_id  = aws_verifiedaccess_instance.main.id
  verified_access_trust_provider_id = aws_verifiedaccess_trust_provider.device[0].id
}

# Verified Access Group
resource "aws_verifiedaccess_group" "internal_apps" {
  verified_access_instance_id = aws_verifiedaccess_instance.main.id

  policy_document = jsonencode({
    Version = "v1"
    Statement = [
      {
        Effect = "permit"
        Principal = {
          AWS = "*"
        }
        Action = "access"
        Resource = "*"
        Condition = {
          StringEquals = {
            "idp:groups" = "[\"engineers\", \"developers\", \"admins\"]"
          }
          StringEqualsIgnoreCase = {
            "device:compliance_status" = "compliant"
          }
        }
      },
      {
        Effect = "forbid"
        Principal = {
          AWS = "*"
        }
        Action = "*"
        Resource = "*"
        Condition = {
          StringEquals = {
            "device:compliance_status" = "non_compliant"
          }
        }
      }
    ]
  })

  tags = {
    Name        = "internal-apps-group"
    Environment = "production"
  }
}

# Verified Access Endpoint (Connects to Internal ALB)
resource "aws_verifiedaccess_endpoint" "nginx" {
  verified_access_group_id   = aws_verifiedaccess_group.internal_apps.id
  application_domain         = var.application_domain
  endpoint_type              = "load-balancer"
  description                = "Internal Nginx Application via Verified Access"

  load_balancer_options {
    protocol        = "http"
    port            = 80
    subnet_ids      = var.public_subnet_ids
    load_balancer_arn = aws_lb.internal.arn
  }

  tags = {
    Name        = "nginx-internal-endpoint"
    Environment = "production"
  }
}

# ------------------------------------------------------------
# Route 53 DNS Record
# ------------------------------------------------------------

data "aws_route53_zone" "main" {
  name         = "company.com"
  private_zone = false
}

resource "aws_route53_record" "verified_access" {
  zone_id = data.aws_route53_zone.main.zone_id
  name    = var.application_domain
  type    = "CNAME"
  ttl     = 300
  records = [aws_verifiedaccess_endpoint.nginx.endpoint_domain]
}

# ------------------------------------------------------------
# Outputs
# ------------------------------------------------------------

output "verified_access_endpoint_domain" {
  description = "Verified Access Endpoint Domain"
  value       = aws_verifiedaccess_endpoint.nginx.endpoint_domain
}

output "application_url" {
  description = "Application URL"
  value       = "https://${var.application_domain}"
}

output "internal_alb_dns" {
  description = "Internal ALB DNS name"
  value       = aws_lb.internal.dns_name
}

output "verified_access_instance_id" {
  description = "Verified Access Instance ID"
  value       = aws_verifiedaccess_instance.main.id
}

output "verified_access_group_id" {
  description = "Verified Access Group ID"
  value       = aws_verifiedaccess_group.internal_apps.id
}
```

---

### Monitoring and Logging

#### CloudWatch Dashboard

```yaml
# CloudWatch Dashboard Configuration
DashboardName: VerifiedAccess-InternalALB

Widgets:
  - Type: metric
    Title: "Verified Access - Access Requests"
    Metrics:
      - namespace: AWS/VerifiedAccess
        metricName: AccessRequestCount
        statistic: Sum

  - Type: metric
    Title: "Verified Access - Access Denied"
    Metrics:
      - namespace: AWS/VerifiedAccess
        metricName: AccessDeniedCount
        statistic: Sum

  - Type: metric
    Title: "Internal ALB - Request Count"
    Metrics:
      - namespace: AWS/ApplicationELB
        metricName: RequestCount
        dimensions:
          LoadBalancer: internal-nginx-alb
        statistic: Sum

  - Type: metric
    Title: "Internal ALB - Target Response Time"
    Metrics:
      - namespace: AWS/ApplicationELB
        metricName: TargetResponseTime
        dimensions:
          LoadBalancer: internal-nginx-alb
        statistic: Average

  - Type: metric
    Title: "Nginx - CPU Utilization"
    Metrics:
      - namespace: AWS/EC2
        metricName: CPUUtilization
        dimensions:
          AutoScalingGroupName: nginx-asg
        statistic: Average
```

#### CloudWatch Alarms

```hcl
# CloudWatch Alarms

# Access Denied Spike Alarm
resource "aws_cloudwatch_metric_alarm" "access_denied_spike" {
  alarm_name          = "verified-access-denied-spike"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "AccessDeniedCount"
  namespace           = "AWS/VerifiedAccess"
  period              = 60
  statistic           = "Sum"
  threshold           = 10
  alarm_description   = "This alarm triggers when access denied count exceeds threshold"
  
  alarm_actions = [aws_sns_topic.alerts.arn]
}

# Internal ALB High Latency Alarm
resource "aws_cloudwatch_metric_alarm" "alb_high_latency" {
  alarm_name          = "internal-alb-high-latency"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "TargetResponseTime"
  namespace           = "AWS/ApplicationELB"
  period              = 60
  statistic           = "Average"
  threshold           = 1
  
  dimensions = {
    LoadBalancer = aws_lb.internal.arn_suffix
  }
  
  alarm_description = "This alarm triggers when ALB latency exceeds 1 second"
  
  alarm_actions = [aws_sns_topic.alerts.arn]
}
```

---

### Troubleshooting Guide

#### Common Issues and Solutions

| Issue | Cause | Solution |
|-------|-------|----------|
| Access Denied - Identity | User not in allowed group | Check IdP group membership |
| Access Denied - Device | Device non-compliant | Run device health check |
| 502 Bad Gateway | Backend unreachable | Check Nginx service status |
| DNS Resolution Failed | CNAME not configured | Update Route 53 record |
| Certificate Error | SSL certificate issue | Verify ACM certificate |
| Timeout | Network connectivity | Check security groups |

#### Diagnostic Commands

```bash
# Check Verified Access endpoint status
aws verifiedaccess get-endpoint \
    --endpoint-id vae-xxxxxxxxx

# Check policy evaluation logs
aws logs filter-log-events \
    --log-group-name /aws/verifiedaccess/policy-evaluation \
    --start-time $(date -u -d '1 hour ago' +%s)000

# Check Internal ALB target health
aws elbv2 describe-target-health \
    --target-group-arn arn:aws:elasticloadbalancing:region:account:targetgroup/nginx-targets/xxx

# Test DNS resolution
nslookup internal-app.company.com

# Check security group rules
aws ec2 describe-security-groups \
    --group-ids sg-verified-access sg-internal-alb sg-nginx-servers
```

---

### Cost Estimation

| Component | Cost (Monthly) |
|-----------|----------------|
| Verified Access Instance | ~$0.052/hour × 730 = ~$38 |
| Verified Access Endpoint | ~$0.052/hour × 730 = ~$38 |
| Internal ALB | ~$0.0225/hour × 730 = ~$16 |
| ALB LCU Charges | ~$0.008/LCU-hour × usage |
| EC2 Instances (t3.medium × 2) | ~$30.37 × 2 = ~$61 |
| Route 53 Queries | ~$0.40 per million queries |
| **Estimated Total** | **~$150-200/month** |

---

### Security Best Practices

1. **Default Deny**: Always start with deny-all policy
2. **Least Privilege**: Grant minimum required access
3. **Device Compliance**: Enforce device health checks
4. **MFA**: Require MFA for sensitive applications
5. **Audit Logging**: Enable CloudTrail and CloudWatch logs
6. **Regular Reviews**: Review access policies quarterly
7. **Incident Response**: Have runbooks for access issues
8. **Encryption**: Use HTTPS for all communications

---

### Summary

Internal ALB ကို AWS Verified Access နဲ့ external ကနေ ဝင်ခွင့်ပေးတာဟာ:

| Advantage | Description |
|-----------|-------------|
| ✅ **VPN မလိုပါ** | Zero Trust approach နဲ့ လုံခြုံစွာ ဝင်ခွင့်ပေးနိုင် |
| ✅ **Identity-based** | User ဘယ်သူလဲဆိုတာ အတည်ပြုပြီး ဝင်ခွင့်ပေး |
| ✅ **Device Posture** | Device လုံခြုံမှ ဝင်ခွင့်ပေး |
| ✅ **Policy-driven** | Cedar policy တွေနဲ့ fine-grained control |
| ✅ **Real-time** | တစ်ချိန်တည်းမှာ စစ်ဆေးပြီး ဆုံးဖြတ် |
| ✅ **Auditable** | အားလုံးကို log တင်ထားနိုင် |

ဒီ approach က traditional VPN တွေထက် ပိုလုံခြုံပြီး manage လုပ်ရလွယ်ကူပါတယ်။
