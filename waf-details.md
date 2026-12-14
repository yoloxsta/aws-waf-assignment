# AWS WAF Complete Technical Reference

AWS WAF ၏ Technical Components အားလုံးကို အသေးစိတ် ရှင်းပြထားသော Document ဖြစ်ပါသည်။

---

## Table of Contents

1. [Web ACL](#1-web-acl)
2. [Rules](#2-rules)
3. [Rule Groups](#3-rule-groups)
4. [IP Sets](#4-ip-sets)
5. [Regex Pattern Sets](#5-regex-pattern-sets)
6. [Match Statements (Rule Conditions)](#6-match-statements-rule-conditions)
7. [Inspect (Request Components)](#7-inspect-request-components)
8. [Actions](#8-actions)
9. [Action Override](#9-action-override)
10. [Visibility Config](#10-visibility-config)
11. [Field to Match](#11-field-to-match)
12. [Text Transformations](#12-text-transformations)
13. [Complete Rule Examples](#13-complete-rule-examples)

---

## 1. Web ACL

### Definition

**Web ACL (Web Access Control List)** သည် AWS WAF ၏ အဓိက Container ဖြစ်သည်။ Rules များ၊ Rule Groups များကို ဤ Web ACL အတွင်း ထည့်သွင်းထားပါသည်။

### Architecture

```
┌─────────────────────────────────────────────────────────────────────────┐
│                              Web ACL                                     │
│                                                                          │
│  ┌─────────────────────────────────────────────────────────────────┐    │
│  │                        Rules (Priority Order)                     │    │
│  │                                                                   │    │
│  │   Priority 1: Rule A ──→ Match? ──→ Action                       │    │
│  │   Priority 2: Rule B ──→ Match? ──→ Action                       │    │
│  │   Priority 3: Rule Group C (Contains multiple rules)             │    │
│  │   Priority 4: Rule D ──→ Match? ──→ Action                       │    │
│  └─────────────────────────────────────────────────────────────────┘    │
│                                                                          │
│  ┌─────────────────────────────────────────────────────────────────┐    │
│  │                     Default Action                                │    │
│  │                                                                   │    │
│  │     If no rules match → Default Action (ALLOW or BLOCK)          │    │
│  └─────────────────────────────────────────────────────────────────┘    │
│                                                                          │
│  ┌─────────────────────────────────────────────────────────────────┐    │
│  │                   Visibility Config                               │    │
│  │                                                                   │    │
│  │   - CloudWatch Metrics: Enabled/Disabled                         │    │
│  │   - Sampled Requests: Enabled/Disabled                           │    │
│  │   - Metric Name: "MyWebACL"                                      │    │
│  └─────────────────────────────────────────────────────────────────┘    │
└─────────────────────────────────────────────────────────────────────────┘
                                    │
                                    ▼
                        ┌───────────────────┐
                        │  AWS Resources    │
                        │  (ALB, CloudFront,│
                        │   API Gateway)    │
                        └───────────────────┘
```

### Web ACL Properties

| Property | Type | Description | မြန်မာလိုရှင်းပြချက် |
|----------|------|-------------|-------------------|
| **Name** | String | Web ACL ၏ အမည် | Web ACL ကို ခေါ်ဝေါ်ရန် အမည် |
| **ID** | String | Auto-generated unique ID | AWS က အလိုအလျောက် ဖန်တီးပေးတဲ့ သီးခြား ID |
| **ARN** | String | Amazon Resource Name | AWS Resource ကို ဖော်ပြတဲ့ လမ်းကြောင်း |
| **Scope** | Enum | REGIONAL or CLOUDFRONT | အသုံးပြုမည့် နယ်ပယ် (Regional = ALB/API Gateway, CloudFront = Global) |
| **DefaultAction** | Object | ALLOW or BLOCK | Rule မကိုက်ညီရင် လုပ်မည့် လုပ်ဆောင်ချက် |
| **Rules** | List | List of rules | Rule စာရင်း |
| **VisibilityConfig** | Object | Metrics and sampling | Monitoring ဆိုင်ရာ ချိန်ညှိချက်များ |

### Default Action

Default Action သည် Request တစ်ခုသည် Web ACL ရှိ Rules အားလုံးနှင့် မကိုက်ညီပါက လုပ်ဆောင်မည့် Action ဖြစ်သည်။

| Default Action | Behavior | အသုံးပြုသင့်သည့်အခြေအနေ |
|----------------|----------|---------------------|
| **ALLOW** | Request ကို ခွင့်ပြုသည် | ပုံမှန် Web Applications များ (ပို၍ အသုံးများသည်) |
| **BLOCK** | Request ကို ပိတ်ပင်သည် | အလွန်လုံခြုံရမည့် စနစ်များ |

```
Default Action = ALLOW

Request Flow:
  → Rule 1 စစ်ဆေး → Match မရ
  → Rule 2 စစ်ဆေး → Match မရ
  → Rule 3 စစ်ဆေး → Match မရ
  → Default Action = ALLOW
  → ✅ Request ကို ခွင့်ပြုတယ်
```

---

## 2. Rules

### Definition

**Rule** သည် Request တစ်ခုကို စစ်ဆေးရန် Condition (Match Statement) နှင့် ထို Condition ကိုက်ညီပါက လုပ်ဆောင်မည့် Action ပါဝင်သည်။

### Rule Types

```
┌─────────────────────────────────────────────────────────────────────────┐
│                           Rule Types                                     │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  1. Regular Rule                                                         │
│     └── Statement: Match condition (e.g., IP match, String match)       │
│     └── Action: ALLOW, BLOCK, COUNT, CAPTCHA                            │
│                                                                          │
│  2. Rate-based Rule                                                      │
│     └── Statement: Rate limit (requests per time window)                │
│     └── Action: BLOCK                                                    │
│                                                                          │
│  3. Managed Rule Group                                                   │
│     └── Statement: AWS-managed rule collection                          │
│     └── OverrideAction: NONE or specific override                       │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

### Rule Properties

| Property | Type | Required | Description | မြန်မာလိုရှင်းပြချက် |
|----------|------|----------|-------------|-------------------|
| **Name** | String | Yes | Rule ၏ အမည် | Rule ကို ခေါ်ဝေါ်ရန် အမည် |
| **Priority** | Integer | Yes | Evaluation order | စစ်ဆေးမည့် အစဉ် (၁ သည် အမြင့်ဆုံး) |
| **Statement** | Object | Yes | Match condition | စစ်ဆေးမည့် အခြေအနေ |
| **Action** | Object | Yes* | ALLOW, BLOCK, COUNT, CAPTCHA | လုပ်ဆောင်မည့် Action |
| **OverrideAction** | Object | Yes* | For managed rule groups | Managed Rule Group အတွက် Action Override |
| **VisibilityConfig** | Object | Yes | Metrics and sampling | Monitoring ဆိုင်ရာ ချိန်ညှိချက် |

*Action သို့မဟုတ် OverrideAction တစ်ခုခုgene

### Rule Priority

Rules များကို Priority အလိုက် စစ်ဆေးသည်။ Priority ၁ သည် အမြင့်ဆုံးဖြစ်ပြီး အရင်စစ်ဆေးသည်။

```
┌─────────────────────────────────────────────────────────────────────────┐
│                        Priority Evaluation Order                         │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│   Priority 1: AWSManagedRulesCommonRuleSet                              │
│        │                                                                 │
│        ├── Match? ──→ Action (BLOCK) ──→ Stop (Terminate)               │
│        │                                                                 │
│        └── No Match ──→ Continue to Priority 2                          │
│                                                                          │
│   Priority 2: AWSManagedRulesSQLiRuleSet                                │
│        │                                                                 │
│        ├── Match? ──→ Action (BLOCK) ──→ Stop (Terminate)               │
│        │                                                                 │
│        └── No Match ──→ Continue to Priority 3                          │
│                                                                          │
│   Priority 3: RateLimitRule                                             │
│        │                                                                 │
│        ├── Match? ──→ Action (BLOCK) ──→ Stop (Terminate)               │
│        │                                                                 │
│        └── No Match ──→ Continue to Priority 4                          │
│                                                                          │
│   ...                                                                    │
│                                                                          │
│   No rules matched ──→ Default Action                                   │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

### Regular Rule Example

```json
{
  "Name": "BlockSQLInjection",
  "Priority": 1,
  "Statement": {
    "SqliMatchStatement": {
      "FieldToMatch": {
        "AllQueryArguments": {}
      },
      "TextTransformations": [
        {
          "Priority": 0,
          "Type": "URL_DECODE"
        }
      ]
    }
  },
  "Action": {
    "Block": {}
  },
  "VisibilityConfig": {
    "SampledRequestsEnabled": true,
    "CloudWatchMetricsEnabled": true,
    "MetricName": "BlockSQLInjection"
  }
}
```

**မြန်မာလို ရှင်းပြချက်:**
- **Name**: Rule အမည် - "BlockSQLInjection"
- **Priority**: စစ်ဆေးမည့် အစဉ် - ၁ (ပထမဆုံးစစ်ဆေးမည်)
- **Statement**: SQL Injection ရှိမရှိ Query Arguments များတွင် စစ်ဆေးမည်
- **Action**: တွေ့ရင် Block လုပ်မည်
- **VisibilityConfig**: CloudWatch Metrics နှင့် Sampled Requests မှတ်တမ်းတင်မည်

### Rate-based Rule Example

```json
{
  "Name": "RateLimitRule",
  "Priority": 100,
  "Statement": {
    "RateBasedStatement": {
      "Limit": 1000,
      "EvaluationWindowSec": 300,
      "AggregateKeyType": "IP",
      "ScopeDownStatement": {
        "ByteMatchStatement": {
          "FieldToMatch": {
            "UriPath": {}
          },
          "PositionalConstraint": "STARTS_WITH",
          "SearchString": "/api/",
          "TextTransformations": []
        }
      }
    }
  },
  "Action": {
    "Block": {}
  },
  "VisibilityConfig": {
    "SampledRequestsEnabled": true,
    "CloudWatchMetricsEnabled": true,
    "MetricName": "RateLimitRule"
  }
}
```

**မြန်မာလို ရှင်းပြချက်:**
- **Limit**: IP တစ်ခုလျှင် ၅ မိနစ်အတွင်း အများဆုံး ၁၀၀၀ request ခွင့်ပြု
- **EvaluationWindowSec**: စစ်ဆေးမည့် အချိန်ကာလ - ၃၀၀ စက္ကန့့ (၅ မိနစ်)
- **AggregateKeyType**: IP address အလိုက် စုစည်းမည်
- **ScopeDownStatement**: /api/ ဖြင့် စသော URL များကိုသာ စစ်ဆေးမည်

---

## 3. Rule Groups

### Definition

**Rule Group** သည် Rules များကို စုစည်းထားသော Collection ဖြစ်သည်။ AWS Managed Rule Groups သို့မဟုတ် ကိုယ်ပိုင် Custom Rule Groups ဖန်တီးနိုင်သည်။

### Rule Group Types

```
┌─────────────────────────────────────────────────────────────────────────┐
│                          Rule Group Types                                │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  1. AWS Managed Rule Groups (AWS စီမံခန့်ခွဲသော Rule Groups)            │
│     ├── AWSManagedRulesCommonRuleSet        (OWASP Top 10)              │
│     ├── AWSManagedRulesAdminProtectionRuleSet (Admin protection)        │
│     ├── AWSManagedRulesKnownBadInputsRuleSet  (Known bad inputs)        │
│     ├── AWSManagedRulesSQLiRuleSet            (SQL Injection)           │
│     ├── AWSManagedRulesLinuxRuleSet           (Linux attacks)           │
│     ├── AWSManagedRulesPHPRuleSet             (PHP attacks)             │
│     ├── AWSManagedRulesWordPressRuleSet       (WordPress exploits)      │
│     └── AWSManagedRulesAnonymousIpList        (Anonymous IPs)           │
│                                                                          │
│  2. AWS Marketplace Managed Rule Groups                                  │
│     └── Third-party vendors (Fortinet, Imperva, etc.)                   │
│                                                                          │
│  3. Custom Rule Groups (အသုံးပြုသူ ဖန်တီးသော Rule Groups)               │
│     └── Create your own collection of rules                             │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

### AWS Managed Rule Groups Details

| Rule Group Name | Protection Type | Rules Count | မြန်မာလိုရှင်းပြချက် |
|-----------------|-----------------|-------------|-------------------|
| **AWSManagedRulesCommonRuleSet** | OWASP Top 10 | ~20 rules | အသုံးများသော Web Vulnerabilities များကို ကာကွယ်သည် |
| **AWSManagedRulesAdminProtectionRuleSet** | Admin Access | ~5 rules | Admin pages များကို ချိန်းချက်ကာကွယ်သည် |
| **AWSManagedRulesKnownBadInputsRuleSet** | Bad Inputs | ~15 rules | သိထားသော အန္တရာယ်ရှိ Input patterns များကို ပိတ်ပင်သည် |
| **AWSManagedRulesSQLiRuleSet** | SQL Injection | ~10 rules | SQL Injection attacks များကို ပိတ်ပင်သည် |
| **AWSManagedRulesXSSRuleSet** | XSS | ~10 rules | Cross-Site Scripting attacks များကို ပိတ်ပင်သည် |
| **AWSManagedRulesLinuxRuleSet** | Linux Attacks | ~15 rules | Linux-specific vulnerabilities များကို ကာကွယ်သည် |
| **AWSManagedRulesPHPRuleSet** | PHP Attacks | ~10 rules | PHP-specific vulnerabilities များကို ကာကွယ်သည် |
| **AWSManagedRulesWordPressRuleSet** | WordPress | ~10 rules | WordPress-specific exploits များကို ပိတ်ပင်သည် |

### Rule Group Properties

| Property | Type | Description | မြန်မာလိုရှင်းပြချက် |
|----------|------|-------------|-------------------|
| **Name** | String | Rule Group အမည် | Rule Group ကို ခေါ်ဝေါ်ရန် အမည် |
| **Scope** | Enum | REGIONAL or CLOUDFRONT | အသုံးပြုမည့် နယ်ပယ် |
| **Capacity** | Integer | Rule capacity units | Rule Group ၏ Capacity (Web ACL capacity limit ကို သတ်မှတ်ရန်) |
| **Rules** | List | List of rules | Rule Group အတွင်းရှိ Rules များ |
| **Description** | String | Description | ဖော်ပြချက် |

### Managed Rule Group Statement

```json
{
  "Name": "AWS-AWSManagedRulesCommonRuleSet",
  "Priority": 1,
  "OverrideAction": {
    "None": {}
  },
  "Statement": {
    "ManagedRuleGroupStatement": {
      "VendorName": "AWS",
      "Name": "AWSManagedRulesCommonRuleSet",
      "ExcludedRules": [],
      "RuleActionOverrides": []
    }
  },
  "VisibilityConfig": {
    "SampledRequestsEnabled": true,
    "CloudWatchMetricsEnabled": true,
    "MetricName": "AWSManagedRulesCommonRuleSet"
  }
}
```

### OverrideAction

Managed Rule Groups အတွက် OverrideAction ကို သတ်မှတ်ရမည်။

| OverrideAction | Description | အသုံးပြုချက် |
|----------------|-------------|------------|
| **None** | Rule Group ၏ default actions ကို အသုံးပြုသည် | ပုံမှန်အတိုင် အသုံးပြုမည် |
| **Count** | Block actions များကို Count အဖြစ် ပြောင်းလဲသည် | Testing အတွက် အသုံးပြုသည် |

```
┌─────────────────────────────────────────────────────────────────────────┐
│                     OverrideAction Examples                              │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  OverrideAction: None                                                    │
│  ├── Rule Group ထဲက Rule တစ်ခုက BLOCK လုပ်မယ် → BLOCK                  │
│  └── Rule Group ထဲက Rule တစ်ခုက COUNT လုပ်မယ် → COUNT                  │
│                                                                          │
│  OverrideAction: Count                                                   │
│  ├── Rule Group ထဲက Rule တစ်ခုက BLOCK လုပ်မယ် → COUNT                  │
│  └── Rule Group ထဲက Rule တစ်ခုက COUNT လုပ်မယ် → COUNT                  │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

### RuleActionOverrides

Rule Group ထဲရှိ Rules တစ်ခုချင်းစီ၏ Action ကို Override လုပ်နိုင်သည်။

```json
{
  "ManagedRuleGroupStatement": {
    "VendorName": "AWS",
    "Name": "AWSManagedRulesCommonRuleSet",
    "RuleActionOverrides": [
      {
        "Name": "SizeRestrictions_BODY",
        "ActionToUse": {
          "Count": {}
        }
      },
      {
        "Name": "GenericRFI_BODY",
        "ActionToUse": {
          "Allow": {}
        }
      }
    ]
  }
}
```

**မြန်မာလို ရှင်းပြချက်:**
- **SizeRestrictions_BODY**: Body size ကြီးလွန်းရင် Block လုပ်မည့်ကို Count အဖြစ် ပြောင်းလဲသည်
- **GenericRFI_BODY**: RFI attack ကို Block လုပ်မည့်ကို Allow အဖြစ် ပြောင်းလဲသည်

### ExcludedRules

Rule Group ထဲရှိ Rules အချို့ကို ချန်လှပ်နိုင်သည်။

```json
{
  "ManagedRuleGroupStatement": {
    "VendorName": "AWS",
    "Name": "AWSManagedRulesCommonRuleSet",
    "ExcludedRules": [
      {
        "Name": "SizeRestrictions_BODY"
      },
      {
        "Name": "GenericRFI_BODY"
      }
    ]
  }
}
```

---

## 4. IP Sets

### Definition

**IP Set** သည် IP addresses သို့မဟုတ် CIDR blocks များကို စုစည်းထားသော Collection ဖြစ်သည်။ Allowlist သို့မဟုတ် Blocklist အဖြစ် အသုံးပြုနိုင်သည်။

### IP Set Properties

| Property | Type | Description | မြန်မာလိုရှင်းပြချက် |
|----------|------|-------------|-------------------|
| **Name** | String | IP Set အမည် | IP Set ကို ခေါ်ဝေါ်ရန် အမည် |
| **Scope** | Enum | REGIONAL or CLOUDFRONT | အသုံးပြုမည့် နယ်ပယ် |
| **IPAddressVersion** | Enum | IPV4 or IPV6 | IP Version အမျိုးအစား |
| **Addresses** | List | List of IP addresses/CIDRs | IP addresses သို့မဟုတ် CIDR blocks စာရင်း |
| **Description** | String | Description | ဖော်ပြချက် |

### IP Address Formats

| Format | Example | Description |
|--------|---------|-------------|
| **Single IP** | `192.0.2.1` | IP address တစ်ခုတည်း |
| **CIDR Block** | `192.0.2.0/24` | IP range တစ်ခု |
| **IPv6 Single** | `2001:0db8:85a3::8a2e:0370:7334` | IPv6 address တစ်ခု |
| **IPv6 CIDR** | `2001:0db8:85a3::/48` | IPv6 range တစ်ခု |

### Create IP Set

**Console:**
1. AWS WAF Console → IP sets → Create IP set
2. Name: `BlockedIPs`
3. Scope: Regional
4. IP address version: IPV4
5. Add addresses:
   - `192.0.2.0/24`
   - `198.51.100.0/24`
   - `203.0.113.50`

### IP Set Reference in Rule

```json
{
  "Name": "BlockMaliciousIPs",
  "Priority": 1,
  "Statement": {
    "IPSetReferenceStatement": {
      "ARN": "arn:aws:wafv2:us-east-1:123456789012:regional/ipset/BlockedIPs/abc123"
    }
  },
  "Action": {
    "Block": {}
  },
  "VisibilityConfig": {
    "SampledRequestsEnabled": true,
    "CloudWatchMetricsEnabled": true,
    "MetricName": "BlockMaliciousIPs"
  }
}
```

### IP Set Limits

| Limit | Value |
|-------|-------|
| Maximum IP addresses per IP Set | 10,000 |
| Maximum IP Sets per account | 100 |
| Maximum CIDR notation | /0 to /32 (IPv4), /0 to /128 (IPv6) |

---

## 5. Regex Pattern Sets

### Definition

**Regex Pattern Set** သည် Regular Expression patterns များကို စုစည်းထားသော Collection ဖြစ်သည်။ Request components များကို Regex patterns ဖြင့် စစ်ဆေးရန် အသုံးပြုသည်။

### Regex Pattern Set Properties

| Property | Type | Description | မြန်မာလိုရှင်းပြချက် |
|----------|------|-------------|-------------------|
| **Name** | String | Regex Pattern Set အမည် | Regex Pattern Set ကို ခေါ်ဝေါ်ရန် အမည် |
| **Scope** | Enum | REGIONAL or CLOUDFRONT | အသုံးပြုမည့် နယ်ပယ် |
| **RegularExpressionList** | List | List of regex patterns | Regex patterns စာရင်း |
| **Description** | String | Description | ဖော်ပြချက် |

### Regex Pattern Examples

| Use Case | Regex Pattern | Description |
|----------|--------------|-------------|
| **SQL Injection Keywords** | `(?i)(select\|insert\|update\|delete\|drop)` | SQL keywords များကို ရှာဖွေသည် |
| **Admin Path** | `^/admin.*` | /admin ဖြင့် စသော paths များ |
| **Bot User Agent** | `(?i)(bot\|crawler\|spider)` | Bot user agents များ |
| **Credit Card** | `\b\d{4}[- ]?\d{4}[- ]?\d{4}[- ]?\d{4}\b` | Credit card numbers |

### Create Regex Pattern Set

```json
{
  "Name": "SQLInjectionPatterns",
  "Scope": "REGIONAL",
  "RegularExpressionList": [
    {
      "RegexString": "(?i)(union.*select)"
    },
    {
      "RegexString": "(?i)(or.*1\\s*=\\s*1)"
    },
    {
      "RegexString": "(?i)(drop\\s+table)"
    }
  ]
}
```

### Regex Pattern Reference in Rule

```json
{
  "Name": "BlockSQLInjectionRegex",
  "Priority": 1,
  "Statement": {
    "RegexMatchStatement": {
      "FieldToMatch": {
        "QueryString": {}
      },
      "RegexPatternSetReferenceStatement": {
        "ARN": "arn:aws:wafv2:us-east-1:123456789012:regional/regexpatternset/SQLInjectionPatterns/xyz789"
      },
      "TextTransformations": [
        {
          "Priority": 0,
          "Type": "URL_DECODE"
        },
        {
          "Priority": 1,
          "Type": "HTML_ENTITY_DECODE"
        }
      ]
    }
  },
  "Action": {
    "Block": {}
  },
  "VisibilityConfig": {
    "SampledRequestsEnabled": true,
    "CloudWatchMetricsEnabled": true,
    "MetricName": "BlockSQLInjectionRegex"
  }
}
```

### Regex Pattern Limits

| Limit | Value |
|-------|-------|
| Maximum regex patterns per set | 200 |
| Maximum regex pattern length | 200 characters |
| Maximum regex pattern sets per account | 100 |

---

## 6. Match Statements (Rule Conditions)

### Definition

**Match Statement** သည် Request တစ်ခုကို ဘယ်လို စစ်ဆေးမည်နည်းဟု သတ်မှတ်သော Condition ဖြစ်သည်။

### Match Statement Types

```
┌─────────────────────────────────────────────────────────────────────────┐
│                      Match Statement Types                               │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  1. ByteMatchStatement                                                   │
│     └── Exact string matching with positional constraints               │
│                                                                          │
│  2. SqliMatchStatement                                                   │
│     └── SQL Injection pattern detection                                  │
│                                                                          │
│  3. XssMatchStatement                                                    │
│     └── Cross-Site Scripting pattern detection                          │
│                                                                          │
│  4. IPSetReferenceStatement                                              │
│     └── IP address matching against IP Set                              │
│                                                                          │
│  5. RegexMatchStatement                                                  │
│     └── Regular expression pattern matching                             │
│                                                                          │
│  6. SizeMatchStatement                                                   │
│     └── Request component size checking                                 │
│                                                                          │
│  7. GeoMatchStatement                                                    │
│     └── Geographic location matching                                    │
│                                                                          │
│  8. RateBasedStatement                                                   │
│     └── Rate limiting based on request count                            │
│                                                                          │
│  9. LabelMatchStatement                                                  │
│     └── Label matching from other rules                                 │
│                                                                          │
│  10. NotStatement                                                        │
│      └── Negate a statement                                             │
│                                                                          │
│  11. AndStatement                                                        │
│      └── Logical AND of multiple statements                             │
│                                                                          │
│  12. OrStatement                                                         │
│      └── Logical OR of multiple statements                              │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

---

### 6.1 ByteMatchStatement

**Description:** Exact string matching with positional constraints (String တစ်ခုကို တိုက်ရိုက် တိုက်စစ်ဆေးသည်)

**Properties:**

| Property | Type | Description | မြန်မာလိုရှင်းပြချက် |
|----------|------|-------------|-------------------|
| **SearchString** | String | String to match | ရှာဖွေမည့် String |
| **FieldToMatch** | Object | Request field to inspect | စစ်ဆေးမည့် Request field |
| **PositionalConstraint** | Enum | Match position | တိုက်ညီမည့် နေရာ |
| **TextTransformations** | List | Text transformations | Text ပြောင်းလဲမှုများ |

**PositionalConstraint Values:**

| Value | Description | Example |
|-------|-------------|---------|
| **EXACTLY** | Exact match | `admin` matches `admin` only |
| **STARTS_WITH** | Starts with string | `admin` matches `administrator` |
| **ENDS_WITH** | Ends with string | `admin` matches `superadmin` |
| **CONTAINS** | Contains string | `admin` matches `myadminpage` |
| **CONTAINS_WORD** | Contains word | `admin` matches `the admin page` |

**Example:**

```json
{
  "ByteMatchStatement": {
    "SearchString": "/admin",
    "FieldToMatch": {
      "UriPath": {}
    },
    "PositionalConstraint": "STARTS_WITH",
    "TextTransformations": [
      {
        "Priority": 0,
        "Type": "LOWERCASE"
      }
    ]
  }
}
```

**မြန်မာလို ရှင်းပြချက်:**
- URL path သည် `/admin` ဖြင့် စတင်လျှင် Match ဖြစ်သည်
- Case-insensitive အတွက် LOWERCASE transformation အသုံးပြုသည်

---

### 6.2 SqliMatchStatement

**Description:** SQL Injection patterns များကို စစ်ဆေးသည်

**Properties:**

| Property | Type | Description | မြန်မာလိုရှင်းပြချက် |
|----------|------|-------------|-------------------|
| **FieldToMatch** | Object | Request field to inspect | စစ်ဆေးမည့် Request field |
| **TextTransformations** | List | Text transformations | Text ပြောင်းလဲမှုများ |
| **SensitivityLevel** | Enum | HIGH or LOW | စစ်ဆေးမှု အဆင့် (HIGH ပိုမို တိကျသည်) |

**Example:**

```json
{
  "SqliMatchStatement": {
    "FieldToMatch": {
      "AllQueryArguments": {}
    },
    "TextTransformations": [
      {
        "Priority": 0,
        "Type": "URL_DECODE"
      },
      {
        "Priority": 1,
        "Type": "HTML_ENTITY_DECODE"
      }
    ],
    "SensitivityLevel": "HIGH"
  }
}
```

**မြန်မာလို ရှင်းပြချက်:**
- Query Arguments အားလုံးကို SQL Injection patterns ဖြင့် စစ်ဆေးသည်
- URL Decode နှင့် HTML Entity Decode ပြုလုပ်ပြီး စစ်ဆေးသည်

---

### 6.3 XssMatchStatement

**Description:** Cross-Site Scripting (XSS) patterns များကို စစ်ဆေးသည်

**Properties:**

| Property | Type | Description | မြန်မာလိုရှင်းပြချက် |
|----------|------|-------------|-------------------|
| **FieldToMatch** | Object | Request field to inspect | စစ်ဆေးမည့် Request field |
| **TextTransformations** | List | Text transformations | Text ပြောင်းလဲမှုများ |

**Example:**

```json
{
  "XssMatchStatement": {
    "FieldToMatch": {
      "Body": {
        "OversizeHandling": "MATCH"
      }
    },
    "TextTransformations": [
      {
        "Priority": 0,
        "Type": "URL_DECODE"
      },
      {
        "Priority": 1,
        "Type": "HTML_ENTITY_DECODE"
      }
    ]
  }
}
```

---

### 6.4 IPSetReferenceStatement

**Description:** IP Set ကို အသုံးပြု၍ IP addresses များကို စစ်ဆေးသည်

**Properties:**

| Property | Type | Description | မြန်မာလိုရှင်းပြချက် |
|----------|------|-------------|-------------------|
| **ARN** | String | IP Set ARN | IP Set ၏ ARN |

**Example:**

```json
{
  "IPSetReferenceStatement": {
    "ARN": "arn:aws:wafv2:us-east-1:123456789012:regional/ipset/BlockedIPs/abc123"
  }
}
```

---

### 6.5 RegexMatchStatement

**Description:** Regular Expression Pattern Set ကို အသုံးပြု၍ Pattern များကို စစ်ဆေးသည်

**Properties:**

| Property | Type | Description | မြန်မာလိုရှင်းပြချက် |
|----------|------|-------------|-------------------|
| **RegexPatternSetReferenceStatement** | Object | Regex Pattern Set reference | Regex Pattern Set ကို ရည်ညွှန်းချက် |
| **FieldToMatch** | Object | Request field to inspect | စစ်ဆေးမည့် Request field |
| **TextTransformations** | List | Text transformations | Text ပြောင်းလဲမှုများ |

**Example:**

```json
{
  "RegexMatchStatement": {
    "FieldToMatch": {
      "UriPath": {}
    },
    "RegexPatternSetReferenceStatement": {
      "ARN": "arn:aws:wafv2:us-east-1:123456789012:regional/regexpatternset/AdminPaths/xyz789"
    },
    "TextTransformations": [
      {
        "Priority": 0,
        "Type": "LOWERCASE"
      }
    ]
  }
}
```

---

### 6.6 SizeMatchStatement

**Description:** Request component ၏ Size (bytes) ကို စစ်ဆေးသည်

**Properties:**

| Property | Type | Description | မြန်မာလိုရှင်းပြချက် |
|----------|------|-------------|-------------------|
| **FieldToMatch** | Object | Request field to inspect | စစ်ဆေးမည့် Request field |
| **ComparisonOperator** | Enum | Comparison operator | နှိုင်းယှဉ်မှု Operator |
| **Size** | Long | Size in bytes | Size (bytes ဖြင့်) |

**ComparisonOperator Values:**

| Value | Description |
|-------|-------------|
| **EQ** | Equal (ညီသည်) |
| **NE** | Not equal (မညီသည်) |
| **LE** | Less than or equal (ငယ်သည် သို့မဟုတ် ညီသည်) |
| **LT** | Less than (ငယ်သည်) |
| **GE** | Greater than or equal (ကြီးသည် သို့မဟုတ် ညီသည်) |
| **GT** | Greater than (ကြီးသည်) |

**Example:**

```json
{
  "SizeMatchStatement": {
    "FieldToMatch": {
      "Body": {
        "OversizeHandling": "MATCH"
      }
    },
    "ComparisonOperator": "GT",
    "Size": 8192
  }
}
```

**မြန်မာလို ရှင်းပြချက်:**
- Request Body size သည် 8192 bytes (8KB) ထက်ကြီးလျှင် Match ဖြစ်သည်

---

### 6.7 GeoMatchStatement

**Description:** Request ၏ Geographic location (Country) ကို စစ်ဆေးသည်

**Properties:**

| Property | Type | Description | မြန်မာလိုရှင်းပြချက် |
|----------|------|-------------|-------------------|
| **CountryCodes** | List | List of country codes | Country codes စာရင်း |
| **ForwardedIPConfig** | Object | Forwarded IP configuration | Forwarded IP ချိန်ညှိချက် |

**Country Codes:**
ISO 3166-1 Alpha-2 format ကို အသုံးပြုသည်။

| Country | Code |
|---------|------|
| United States | US |
| United Kingdom | GB |
| Myanmar | MM |
| Singapore | SG |
| Japan | JP |
| China | CN |
| India | IN |

**Example:**

```json
{
  "GeoMatchStatement": {
    "CountryCodes": ["CN", "RU", "KP"]
  }
}
```

**မြန်မာလို ရှင်းပြချက်:**
- China (CN), Russia (RU), North Korea (KP) တို့မှ လာသော Requests များကို Match ဖြစ်သည်

---

### 6.8 RateBasedStatement

**Description:** Request rate ကို အခြေခံ၍ စစ်ဆေးသည် (Rate Limiting)

**Properties:**

| Property | Type | Description | မြန်မာလိုရှင်းပြချက် |
|----------|------|-------------|-------------------|
| **Limit** | Integer | Maximum requests | အများဆုံး Request အရေအတွက် |
| **EvaluationWindowSec** | Integer | Time window in seconds | စစ်ဆေးမည့် အချိန်ကာလ (စက္ကန့်) |
| **AggregateKeyType** | Enum | IP or FORWARDED_IP | Aggregation Key အမျိုးအစား |
| **ScopeDownStatement** | Object | Optional scope filter | Scope ကျဉ်းသတ်မှု |

**Example:**

```json
{
  "RateBasedStatement": {
    "Limit": 1000,
    "EvaluationWindowSec": 300,
    "AggregateKeyType": "IP",
    "ScopeDownStatement": {
      "ByteMatchStatement": {
        "FieldToMatch": {
          "UriPath": {}
        },
        "PositionalConstraint": "STARTS_WITH",
        "SearchString": "/login",
        "TextTransformations": []
      }
    }
  }
}
```

**မြန်မာလို ရှင်းပြချက်:**
- IP တစ်ခုလျှင် ၅ မိနစ်အတွင်း `/login` path သို့ အများဆုံး ၁၀၀၀ request ခွင့်ပြုသည်

---

### 6.9 LabelMatchStatement

**Description:** Rule တစ်ခုမှ ထုတ်ပေးသော Label ကို အသုံးပြု၍ စစ်ဆေးသည်

**Properties:**

| Property | Type | Description | မြန်မာလိုရှင်းပြချက် |
|----------|------|-------------|-------------------|
| **Scope** | Enum | LABEL or NAMESPACE | Label Scope |
| **Key** | String | Label key | Label Key |

**Example:**

```json
{
  "LabelMatchStatement": {
    "Scope": "LABEL",
    "Key": "awswaf:123456789012:webacl:MyWebACL:TestLabel"
  }
}
```

---

### 6.10 NotStatement

**Description:** Statement တစ်ခုကို Negate လုပ်သည် (ဆန့်ကျင်ဘက် အဖြေ)

**Example:**

```json
{
  "NotStatement": {
    "Statement": {
      "IPSetReferenceStatement": {
        "ARN": "arn:aws:wafv2:us-east-1:123456789012:regional/ipset/AllowedIPs/abc123"
      }
    }
  }
}
```

**မြန်မာလို ရှင်းပြချက်:**
- IP Set တွင် မပါဝင်သော IPs များကို Match ဖြစ်သည်

---

### 6.11 AndStatement

**Description:** Statements များကို Logical AND ဖြင့် ဆက်စပ်သည်

**Properties:**

| Property | Type | Description | မြန်မာလိုရှင်းပြချက် |
|----------|------|-------------|-------------------|
| **Statements** | List | List of statements (max 10) | Statements စာရင်း |

**Example:**

```json
{
  "AndStatement": {
    "Statements": [
      {
        "IPSetReferenceStatement": {
          "ARN": "arn:aws:wafv2:us-east-1:123456789012:regional/ipset/AllowedIPs/abc123"
        }
      },
      {
        "ByteMatchStatement": {
          "FieldToMatch": {
            "UriPath": {}
          },
          "PositionalConstraint": "STARTS_WITH",
          "SearchString": "/admin",
          "TextTransformations": []
        }
      }
    ]
  }
}
```

**မြန်မာလို ရှင်းပြချက်:**
- AllowedIPs IP Set တွင် ပါဝင်ပြီး `/admin` ဖြင့် စတင်သော Requests များကို Match ဖြစ်သည်

---

### 6.12 OrStatement

**Description:** Statements များကို Logical OR ဖြင့် ဆက်စပ်သည်

**Example:**

```json
{
  "OrStatement": {
    "Statements": [
      {
        "ByteMatchStatement": {
          "FieldToMatch": {
            "UriPath": {}
          },
          "PositionalConstraint": "STARTS_WITH",
          "SearchString": "/admin",
          "TextTransformations": []
        }
      },
      {
        "ByteMatchStatement": {
          "FieldToMatch": {
            "UriPath": {}
          },
          "PositionalConstraint": "STARTS_WITH",
          "SearchString": "/api/internal",
          "TextTransformations": []
        }
      }
    ]
  }
}
```

**မြန်မာလို ရှင်းပြချက်:**
- `/admin` သို့မဟုတ် `/api/internal` ဖြင့် စတင်သော Requests များကို Match ဖြစ်သည်

---

## 7. Inspect (Request Components)

### Definition

**Request Components** သည် HTTP Request ၏ အစိတ်အပိုင်းများဖြစ်ပြီး WAF က စစ်ဆေးမည့် နေရာများဖြစ်သည်။

### Available Request Components

```
┌─────────────────────────────────────────────────────────────────────────┐
│                     HTTP Request Structure                               │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  ┌─────────────────────────────────────────────────────────────────┐    │
│  │  Request Line                                                    │    │
│  │  GET /path?query=value HTTP/1.1                                  │    │
│  │  │    │           │                                              │    │
│  │  │    │           └── QueryString                               │    │
│  │  │    └── UriPath                                               │    │
│  │  └── Method                                                     │    │
│  └─────────────────────────────────────────────────────────────────┘    │
│                                                                          │
│  ┌─────────────────────────────────────────────────────────────────┐    │
│  │  Headers                                                         │    │
│  │  Host: example.com                                               │    │
│  │  User-Agent: Mozilla/5.0                                         │    │
│  │  Cookie: session=abc123                                          │    │
│  │  X-Forwarded-For: 192.168.1.1                                    │    │
│  └─────────────────────────────────────────────────────────────────┘    │
│                                                                          │
│  ┌─────────────────────────────────────────────────────────────────┐    │
│  │  Body                                                            │    │
│  │  { "username": "admin", "password": "secret" }                   │    │
│  └─────────────────────────────────────────────────────────────────┘    │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

### FieldToMatch Options

| Field | Description | မြန်မာလိုရှင်းပြချက် |
|-------|-------------|-------------------|
| **UriPath** | URL path (without query string) | URL path (query string မပါ) |
| **QueryString** | Query string | Query string |
| **AllQueryArguments** | All query parameters | Query parameters အားလုံး |
| **SingleHeader** | Specific header | Header တစ်ခု |
| **AllHeaders** | All headers | Headers အားလုံး |
| **Body** | Request body | Request body |
| **Method** | HTTP method (GET, POST, etc.) | HTTP method |
| **Cookies** | All cookies | Cookies အားလုံး |
| **SingleQueryArgument** | Specific query parameter | Query parameter တစ်ခု |
| **JA3Fingerprint** | TLS fingerprint | TLS fingerprint |

---

### 7.1 UriPath

**Description:** URL path ကို စစ်ဆေးသည် (Query string မပါဝင်ပါ)

```
URL: https://example.com/admin/users?page=1
                      └─────────┘
                       UriPath
```

**Example:**

```json
{
  "FieldToMatch": {
    "UriPath": {}
  }
}
```

---

### 7.2 QueryString

**Description:** Query string ကို စစ်ဆေးသည်

```
URL: https://example.com/admin/users?page=1&sort=name
                                └───────────────┘
                                  QueryString
```

**Example:**

```json
{
  "FieldToMatch": {
    "QueryString": {}
  }
}
```

---

### 7.3 AllQueryArguments

**Description:** Query parameters အားလုံးကို စစ်ဆေးသည်

```
URL: https://example.com/search?q=test&category=books
                              └─┘ └──────┘
                          All Query Arguments
```

**Example:**

```json
{
  "FieldToMatch": {
    "AllQueryArguments": {}
  }
}
```

---

### 7.4 SingleQueryArgument

**Description:** Query parameter တစ်ခုကို စစ်ဆေးသည်

```
URL: https://example.com/search?q=test&category=books
                                  └──────┘
                            Single Argument
```

**Example:**

```json
{
  "FieldToMatch": {
    "SingleQueryArgument": {
      "Name": "q"
    }
  }
}
```

---

### 7.5 SingleHeader

**Description:** Header တစ်ခုကို စစ်ဆေးသည်

**Example:**

```json
{
  "FieldToMatch": {
    "SingleHeader": {
      "Name": "User-Agent"
    }
  }
}
```

---

### 7.6 AllHeaders

**Description:** Headers အားလုံးကို စစ်ဆေးသည်

**Example:**

```json
{
  "FieldToMatch": {
    "AllHeaders": {}
  }
}
```

---

### 7.7 Body

**Description:** Request body ကို စစ်ဆေးသည်

**Properties:**

| Property | Type | Description |
|----------|------|-------------|
| **OversizeHandling** | Enum | How to handle oversize body |

**OversizeHandling Values:**

| Value | Description | မြန်မာလိုရှင်းပြချက် |
|-------|-------------|-------------------|
| **MATCH** | Treat as match | Match အဖြစ် သတ်မှတ်သည် |
| **NO_MATCH** | Treat as no match | No match အဖြစ် သတ်မှတ်သည် |
| **CONTINUE** | Continue inspection | ဆက်လက် စစ်ဆေးသည် |

**Example:**

```json
{
  "FieldToMatch": {
    "Body": {
      "OversizeHandling": "MATCH"
    }
  }
}
```

**Body Size Limits:**
- CloudFront: 64 KB
- Regional (ALB/API Gateway): 8 KB

---

### 7.8 Method

**Description:** HTTP method ကို စစ်ဆေးသည် (GET, POST, PUT, DELETE, etc.)

**Example:**

```json
{
  "FieldToMatch": {
    "Method": {}
  }
}
```

---

### 7.9 Cookies

**Description:** Cookies အားလုံးကို စစ်ဆေးသည်

**Example:**

```json
{
  "FieldToMatch": {
    "Cookies": {
      "MatchPattern": {
        "All": {}
      },
      "MatchScope": "ALL",
      "OversizeHandling": "MATCH"
    }
  }
}
```

---

### 7.10 JA3Fingerprint

**Description:** TLS client fingerprint ကို စစ်ဆေးသည် (Bot detection)

**Example:**

```json
{
  "FieldToMatch": {
    "JA3Fingerprint": {}
  }
}
```

---

## 8. Actions

### Definition

**Action** သည် Rule တစ်ခု Match ဖြစ်ပါက လုပ်ဆောင်မည့် အရာဖြစ်သည်။

### Action Types

```
┌─────────────────────────────────────────────────────────────────────────┐
│                          Action Types                                    │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  1. ALLOW ✅                                                             │
│     └── Request ကို ခွင့်ပြုပြီး Web ACL ကို ထွက်သည်                       │
│                                                                          │
│  2. BLOCK 🚫                                                             │
│     └── Request ကို ပိတ်ပင်ပြီး Web ACL ကို ထွက်သည်                       │
│                                                                          │
│  3. COUNT 🔢                                                             │
│     └── Request ကို မှတ်တမ်းတင်ပြီး ဆက်လက် စစ်ဆေးသည်                     │
│                                                                          │
│  4. CAPTCHA 🤖                                                            │
│     └── CAPTCHA challenge ပေးပြီး အဖြေကို စစ်ဆေးသည်                       │
│                                                                          │
│  5. CHALLENGE 🔐                                                          │
│     └── Silent challenge (JavaScript) ပေးသည်                             │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

---

### 8.1 ALLOW Action

**Description:** Request ကို ခွင့်ပြုသည်။ နောက်ထပ် Rules များကို မစစ်ဆေးတော့ပါ။

**Behavior:**
- Terminating action (Web ACL ကနေ ထွက်သည်)
- Request ကို origin သို့ ပို့သည်
- Metrics တွင် "Allowed" အဖြစ် မှတ်တမ်းတင်သည်

**Example:**

```json
{
  "Action": {
    "Allow": {}
  }
}
```

**Custom Response (Optional):**

```json
{
  "Action": {
    "Allow": {
      "CustomRequestHandling": {
        "InsertHeaders": [
          {
            "Name": "X-WAF-Status",
            "Value": "Allowed"
          }
        ]
      }
    }
  }
}
```

---

### 8.2 BLOCK Action

**Description:** Request ကို ပိတ်ပင်သည်။ နောက်ထပ် Rules များကို မစစ်ဆေးတော့ပါ။

**Behavior:**
- Terminating action
- Request ကို ပိတ်ပင်သည်
- HTTP 403 (default) သို့မဟုတ် Custom Response ပြန်ပို့သည်
- Metrics တွင် "Blocked" အဖြစ် မှတ်တမ်းတင်သည်

**Example:**

```json
{
  "Action": {
    "Block": {}
  }
}
```

**Custom Response:**

```json
{
  "Action": {
    "Block": {
      "CustomResponse": {
        "ResponseCode": 403,
        "CustomResponseBodyKey": "blocked_response",
        "ResponseHeaders": [
          {
            "Name": "X-Block-Reason",
            "Value": "SQL-Injection-Detected"
          }
        ]
      }
    }
  }
}
```

---

### 8.3 COUNT Action

**Description:** Request ကို မှတ်တမ်းတင်သည်။ နောက်ထပ် Rules များကို ဆက်လက် စစ်ဆေးသည်။

**Behavior:**
- Non-terminating action
- Request ကို ပိတ်ပင်ခြင်း မရှိပါ
- Metrics တွင် "Counted" အဖြစ် မှတ်တမ်းတင်သည်
- Testing အတွက် အသုံးများသည်

**Example:**

```json
{
  "Action": {
    "Count": {}
  }
}
```

**Use Cases:**
- New rules ကို Testing လုပ်ချင်သည့်အခါ
- False positives ကို ရှာဖွေချင်သည့်အခါ
- Traffic analysis အတွက်

---

### 8.4 CAPTCHA Action

**Description:** Request ကို CAPTCHA challenge ပေးသည်။

**Behavior:**
- Terminating action (initially)
- User က CAPTCHA ကို ဖြေရှင်းပါက ALLOW သို့ ပြောင်းသည်
- Bot များကို စစ်ထုတ်ရန် အသုံးပြုသည်

**Example:**

```json
{
  "Action": {
    "Captcha": {
      "CustomRequestHandling": {
        "InsertHeaders": [
          {
            "Name": "X-CAPTCHA-Required",
            "Value": "true"
          }
        ]
      }
    }
  }
}
```

**CAPTCHA Configuration:**

```json
{
  "CaptchaConfig": {
    "ImmunityTimeProperty": {
      "ImmunityTime": 300
    }
  }
}
```

**ImmunityTime:** CAPTCHA ဖြေရှင်းပြီးနောက် စက္ကန့်ဘယ်လောက် ကြာမှ ထပ်မေးမည်နည်း

---

### 8.5 CHALLENGE Action

**Description:** Silent JavaScript challenge ပေးသည် (Browser ဖြင့် ဝင်ရောက်နေကြောင်း အတည်ပြုသည်)

**Behavior:**
- Browser တွင် JavaScript  run နိုင်မှသာ ခွင့်ပြုသည်
- Simple bots များကို စစ်ထုတ်သည်
- User ကို မမြင်ရပါ (Background တွင် လုပ်ဆောင်သည်)

**Example:**

```json
{
  "Action": {
    "Challenge": {
      "CustomRequestHandling": {
        "InsertHeaders": [
          {
            "Name": "X-Challenge-Passed",
            "Value": "true"
          }
        ]
      }
    }
  }
}
```

---

### Action Comparison Table

| Action | Terminating? | Behavior | Use Case |
|--------|-------------|----------|----------|
| **ALLOW** | Yes | Request ခွင့်ပြုသည် | Whitelist rules |
| **BLOCK** | Yes | Request ပိတ်ပင်သည် | Attack blocking |
| **COUNT** | No | မှတ်တမ်းတင်သည် | Testing, Analysis |
| **CAPTCHA** | Yes* | Challenge ပေးသည် | Bot detection |
| **CHALLENGE** | Yes* | Silent challenge | Bot detection |

*CAPTCHA/CHALLENGE ကို ဖြေရှင်းပါက ALLOW ဖြစ်သွားသည်

---

## 9. Action Override

### Definition

**Action Override** သည် Managed Rule Group ထဲရှိ Rules များ၏ Action ကို Override လုပ်ရန် အသုံးပြုသည်။

### Use Cases

| Use Case | Description |
|----------|-------------|
| **Testing** | Block actions များကို Count အဖြစ် ပြောင်းလဲသည် |
| **False Positive Fix** | Rule တစ်ခုကို Allow အဖြစ် ပြောင်းလဲသည် |
| **Custom Behavior** | Rule တစ်ခုချင်းစီကို ချိန်ညှိသည် |

### Example

```json
{
  "Statement": {
    "ManagedRuleGroupStatement": {
      "VendorName": "AWS",
      "Name": "AWSManagedRulesCommonRuleSet",
      "RuleActionOverrides": [
        {
          "Name": "SizeRestrictions_BODY",
          "ActionToUse": {
            "Count": {}
          }
        },
        {
          "Name": "CrossSiteScripting_COOKIE",
          "ActionToUse": {
            "Allow": {}
          }
        }
      ]
    }
  }
}
```

**မြန်မာလို ရှင်းပြချက်:**
- `SizeRestrictions_BODY` Rule ကို Block မှ Count အဖြစ် ပြောင်းလဲသည်
- `CrossSiteScripting_COOKIE` Rule ကို Block မှ Allow အဖြစ် ပြောင်းလဲသည်

---

## 10. Visibility Config

### Definition

**VisibilityConfig** သည် Rule ၏ Monitoring နှင့် Logging ဆိုင်ရာ Settings များဖြစ်သည်။

### Properties

| Property | Type | Required | Description | မြန်မာလိုရှင်းပြချက် |
|----------|------|----------|-------------|-------------------|
| **SampledRequestsEnabled** | Boolean | Yes | Enable sampled requests | Sampled requests မှတ်တမ်းတင်မည် |
| **CloudWatchMetricsEnabled** | Boolean | Yes | Enable CloudWatch metrics | CloudWatch metrics တိုင်းတာမည် |
| **MetricName** | String | Yes | Metric name | Metric အမည် |

### Example

```json
{
  "VisibilityConfig": {
    "SampledRequestsEnabled": true,
    "CloudWatchMetricsEnabled": true,
    "MetricName": "MyRuleMetric"
  }
}
```

### Sampled Requests

- Web ACL တစ်ခုလျှင် အများဆုံး 100 sampled requests per rule
- 5 minute window တစ်ခုလျှင် update ဖြစ်သည်
- Request details များကို ကြည့်ရှုနိုင်သည်

### CloudWatch Metrics

| Metric | Description |
|--------|-------------|
| **AllowedRequests** | Allowed request count |
| **BlockedRequests** | Blocked request count |
| **CountedRequests** | Counted request count |
| **PassedRequests** | Passed request count |

---

## 11. Field to Match

### Definition

**FieldToMatch** သည် Request ထဲမှ ဘယ် Component ကို စစ်ဆေးမည်နည်းဟု သတ်မှတ်သည်။

### Complete FieldToMatch Options

```json
// UriPath - URL Path
{
  "FieldToMatch": {
    "UriPath": {}
  }
}

// QueryString - Query String
{
  "FieldToMatch": {
    "QueryString": {}
  }
}

// AllQueryArguments - All Query Parameters
{
  "FieldToMatch": {
    "AllQueryArguments": {}
  }
}

// SingleQueryArgument - Specific Query Parameter
{
  "FieldToMatch": {
    "SingleQueryArgument": {
      "Name": "search"
    }
  }
}

// SingleHeader - Specific Header
{
  "FieldToMatch": {
    "SingleHeader": {
      "Name": "User-Agent"
    }
  }
}

// AllHeaders - All Headers
{
  "FieldToMatch": {
    "AllHeaders": {}
  }
}

// Body - Request Body
{
  "FieldToMatch": {
    "Body": {
      "OversizeHandling": "MATCH"
    }
  }
}

// Method - HTTP Method
{
  "FieldToMatch": {
    "Method": {}
  }
}

// Cookies - All Cookies
{
  "FieldToMatch": {
    "Cookies": {
      "MatchPattern": {
        "All": {}
      },
      "MatchScope": "ALL",
      "OversizeHandling": "MATCH"
    }
  }
}

// SingleCookie - Specific Cookie
{
  "FieldToMatch": {
    "SingleCookie": {
      "Name": "session"
    }
  }
}

// JA3Fingerprint - TLS Fingerprint
{
  "FieldToMatch": {
    "JA3Fingerprint": {}
  }
}
```

---

## 12. Text Transformations

### Definition

**Text Transformations** သည် Request field ကို စစ်ဆေးမီ Text ကို ပြောင်းလဲရန် အသုံးပြုသည်။

### Available Transformations

| Transformation | Description | မြန်မာလိုရှင်းပြချက် |
|----------------|-------------|-------------------|
| **NONE** | No transformation | ဘာမှ မပြောင်းလဲပါ |
| **COMPRESS_WHITE_SPACE** | Replace whitespace with single space | Whitespace များကို space တစ်ခုအဖြစ် ပြောင်းလဲသည် |
| **HTML_ENTITY_DECODE** | Decode HTML entities | HTML entities ကို decode လုပ်သည် |
| **LOWERCASE** | Convert to lowercase | Lowercase အဖြစ် ပြောင်းလဲသည် |
| **CMD_LINE** | Command line processing | Command line အတွက် process လုပ်သည် |
| **URL_DECODE** | URL decode | URL decode လုပ်သည် |
| **URL_DECODE_UNI** | URL decode with Unicode | Unicode ပါ URL decode လုပ်သည် |
| **BASE64_DECODE** | Base64 decode | Base64 decode လုပ်သည် |
| **HEX_DECODE** | Hex decode | Hex decode လုပ်သည် |
| **MD5** | MD5 hash | MD5 hash ထုတ်သည် |
| **NORMALIZE_PATH** | Normalize path | Path ကို normalize လုပ်သည် |
| **NORMALIZE_PATH_WIN** | Windows path normalize | Windows path ကို normalize လုပ်သည် |
| **REMOVE_NULLS** | Remove null characters | Null characters များကို ဖယ်ရှားသည် |
| **REPLACE_NULLS** | Replace nulls with space | Null characters များကို space ဖြင့် အစားထိုးသည် |
| **SQL_COMMENT_DECODE** | Remove SQL comments | SQL comments များကို ဖယ်ရှားသည် |

### Example

```json
{
  "TextTransformations": [
    {
      "Priority": 0,
      "Type": "URL_DECODE"
    },
    {
      "Priority": 1,
      "Type": "HTML_ENTITY_DECODE"
    },
    {
      "Priority": 2,
      "Type": "LOWERCASE"
    }
  ]
}
```

**မြန်မာလို ရှင်းပြချက်:**
1. **Priority 0**: URL decode လုပ်သည် (`%20` → space)
2. **Priority 1**: HTML entities decode လုပ်သည် (`&lt;` → `<`)
3. **Priority 2**: Lowercase အဖြစ် ပြောင်းလဲသည် (`ADMIN` → `admin`)

---

## 13. Complete Rule Examples

### Example 1: Block SQL Injection in Query Parameters

```json
{
  "Name": "BlockSQLInjection",
  "Priority": 1,
  "Statement": {
    "SqliMatchStatement": {
      "FieldToMatch": {
        "AllQueryArguments": {}
      },
      "TextTransformations": [
        {
          "Priority": 0,
          "Type": "URL_DECODE"
        }
      ],
      "SensitivityLevel": "HIGH"
    }
  },
  "Action": {
    "Block": {
      "CustomResponse": {
        "ResponseCode": 403,
        "ResponseHeaders": [
          {
            "Name": "X-Block-Reason",
            "Value": "SQL-Injection-Detected"
          }
        ]
      }
    }
  },
  "VisibilityConfig": {
    "SampledRequestsEnabled": true,
    "CloudWatchMetricsEnabled": true,
    "MetricName": "BlockSQLInjection"
  }
}
```

---

### Example 2: Allow Only Specific IPs for Admin Path

```json
{
  "Name": "AdminIPWhitelist",
  "Priority": 1,
  "Statement": {
    "AndStatement": {
      "Statements": [
        {
          "ByteMatchStatement": {
            "FieldToMatch": {
              "UriPath": {}
            },
            "PositionalConstraint": "STARTS_WITH",
            "SearchString": "/admin",
            "TextTransformations": [
              {
                "Priority": 0,
                "Type": "LOWERCASE"
              }
            ]
          }
        },
        {
          "NotStatement": {
            "Statement": {
              "IPSetReferenceStatement": {
                "ARN": "arn:aws:wafv2:us-east-1:123456789012:regional/ipset/AdminIPs/abc123"
              }
            }
          }
        }
      ]
    }
  },
  "Action": {
    "Block": {
      "CustomResponse": {
        "ResponseCode": 403,
        "ResponseHeaders": [
          {
            "Name": "X-Block-Reason",
            "Value": "Admin-Access-Denied"
          }
        ]
      }
    }
  },
  "VisibilityConfig": {
    "SampledRequestsEnabled": true,
    "CloudWatchMetricsEnabled": true,
    "MetricName": "AdminIPWhitelist"
  }
}
```

---

### Example 3: Rate Limiting for Login Endpoint

```json
{
  "Name": "LoginRateLimit",
  "Priority": 10,
  "Statement": {
    "RateBasedStatement": {
      "Limit": 10,
      "EvaluationWindowSec": 60,
      "AggregateKeyType": "IP",
      "ScopeDownStatement": {
        "OrStatement": {
          "Statements": [
            {
              "ByteMatchStatement": {
                "FieldToMatch": {
                  "UriPath": {}
                },
                "PositionalConstraint": "EXACTLY",
                "SearchString": "/login",
                "TextTransformations": []
              }
            },
            {
              "ByteMatchStatement": {
                "FieldToMatch": {
                  "UriPath": {}
                },
                "PositionalConstraint": "EXACTLY",
                "SearchString": "/api/auth",
                "TextTransformations": []
              }
            }
          ]
        }
      }
    }
  },
  "Action": {
    "Block": {
      "CustomResponse": {
        "ResponseCode": 429,
        "ResponseHeaders": [
          {
            "Name": "X-Block-Reason",
            "Value": "Rate-Limit-Exceeded"
          },
          {
            "Name": "Retry-After",
            "Value": "60"
          }
        ]
      }
    }
  },
  "VisibilityConfig": {
    "SampledRequestsEnabled": true,
    "CloudWatchMetricsEnabled": true,
    "MetricName": "LoginRateLimit"
  }
}
```

---

### Example 4: Block Countries with CAPTCHA Fallback

```json
{
  "Name": "GeoBlockWithCaptcha",
  "Priority": 5,
  "Statement": {
    "GeoMatchStatement": {
      "CountryCodes": ["CN", "RU"]
    }
  },
  "Action": {
    "Captcha": {}
  },
  "CaptchaConfig": {
    "ImmunityTimeProperty": {
      "ImmunityTime": 300
    }
  },
  "VisibilityConfig": {
    "SampledRequestsEnabled": true,
    "CloudWatchMetricsEnabled": true,
    "MetricName": "GeoBlockWithCaptcha"
  }
}
```

---

### Example 5: Block Large Request Body

```json
{
  "Name": "BlockLargeBody",
  "Priority": 20,
  "Statement": {
    "SizeMatchStatement": {
      "FieldToMatch": {
        "Body": {
          "OversizeHandling": "MATCH"
        }
      },
      "ComparisonOperator": "GT",
      "Size": 8192
    }
  },
  "Action": {
    "Block": {
      "CustomResponse": {
        "ResponseCode": 413,
        "ResponseHeaders": [
          {
            "Name": "X-Block-Reason",
            "Value": "Body-Too-Large"
          }
        ]
      }
    }
  },
  "VisibilityConfig": {
    "SampledRequestsEnabled": true,
    "CloudWatchMetricsEnabled": true,
    "MetricName": "BlockLargeBody"
  }
}
```

---

### Example 6: Block User Agents with Regex

```json
{
  "Name": "BlockBadBots",
  "Priority": 2,
  "Statement": {
    "RegexMatchStatement": {
      "FieldToMatch": {
        "SingleHeader": {
          "Name": "User-Agent"
        }
      },
      "RegexPatternSetReferenceStatement": {
        "ARN": "arn:aws:wafv2:us-east-1:123456789012:regional/regexpatternset/BadBotPatterns/xyz789"
      },
      "TextTransformations": [
        {
          "Priority": 0,
          "Type": "LOWERCASE"
        }
      ]
    }
  },
  "Action": {
    "Block": {}
  },
  "VisibilityConfig": {
    "SampledRequestsEnabled": true,
    "CloudWatchMetricsEnabled": true,
    "MetricName": "BlockBadBots"
  }
}
```

---

## Summary

### Quick Reference

| Component | Purpose | Key Properties |
|-----------|---------|---------------|
| **Web ACL** | Main container | Name, DefaultAction, Rules, Scope |
| **Rule** | Match condition + Action | Name, Priority, Statement, Action |
| **Rule Group** | Collection of rules | Name, Capacity, Rules |
| **IP Set** | IP address collection | Name, Addresses, IPAddressVersion |
| **Regex Pattern Set** | Regex patterns collection | Name, RegularExpressionList |
| **Match Statement** | Match condition | Type, FieldToMatch, Constraints |
| **Action** | What to do on match | ALLOW, BLOCK, COUNT, CAPTCHA, CHALLENGE |
| **Visibility Config** | Monitoring settings | SampledRequestsEnabled, CloudWatchMetricsEnabled |

---

**Document Version:** 1.0  
**Last Updated:** December 2024
