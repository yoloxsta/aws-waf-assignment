# AWS WAF Quick Reference Guide

## Core Concepts

### What is AWS WAF?
AWS WAF (Web Application Firewall) is a managed service that protects web applications from common web exploits at Layer 7 (Application Layer).

### Key Components

| Component | Description | Example |
|-----------|-------------|---------|
| **Web ACL** | Container for rules; the main WAF resource | `waf-demo-web-acl` |
| **Rules** | Conditions to match requests | Block if IP in blocklist |
| **Rule Groups** | Collection of rules | AWS Managed Core Rule Set |
| **IP Sets** | Group of IP addresses | `192.168.1.0/24` |
| **Regex Patterns** | Regular expression matching | `^/admin.*` |

---

## Rule Types

### 1. Managed Rule Groups (AWS Managed)

| Rule Group | Protection | Priority |
|------------|------------|----------|
| **CoreRuleSet** | OWASP Top 10 | High |
| **SQLiRuleSet** | SQL Injection | High |
| **XSSRuleSet** | Cross-Site Scripting | High |
| **LinuxRuleSet** | Linux-specific attacks | Medium |
| **PHPRuleSet** | PHP vulnerabilities | Medium |
| **WordPressRuleSet** | WordPress exploits | Medium |

### 2. Rate-Based Rules

```
Limit: 1000 requests per 5 minutes per IP
Evaluation Window: 300 seconds
Action: Block
```

### 3. IP-Based Rules

```
IP Set: List of IP addresses or CIDR blocks
Action: Allow or Block
```

### 4. Geographic Rules

```
Countries: US, UK, CA
Action: Allow only from these countries
```

### 5. Custom Rules

```
Condition: Header, Query String, URI, Body
Operator: Contains, Starts with, Regex match
Action: Allow, Block, Count
```

---

## AWS CLI Commands

### Create Web ACL

```bash
aws wafv2 create-web-acl \
    --name "my-web-acl" \
    --scope REGIONAL \
    --default-action Allow={} \
    --region us-east-1
```

### List Web ACLs

```bash
aws wafv2 list-web-acls \
    --scope REGIONAL \
    --region us-east-1
```

### Associate Web ACL with ALB

```bash
aws wafv2 associate-web-acl \
    --web-acl-arn "arn:aws:wafv2:..." \
    --resource-arn "arn:aws:elasticloadbalancing:..."
```

### Get Web ACL Details

```bash
aws wafv2 get-web-acl \
    --name "my-web-acl" \
    --scope REGIONAL \
    --id "WEB_ACL_ID" \
    --region us-east-1
```

---

## Testing Attack Patterns

### SQL Injection Tests

```bash
# Basic SQL Injection
curl "http://example.com/?id=1%20OR%201=1"

# UNION Injection
curl "http://example.com/?id=1%20UNION%20SELECT%20*%20FROM%20users"

# Comment Injection
curl "http://example.com/?id=1';%20DROP%20TABLE%20users;--"
```

### XSS Tests

```bash
# Script Tag
curl "http://example.com/?search=<script>alert('xss')</script>"

# Event Handler
curl "http://example.com/?search=<img%20src=x%20onerror=alert('xss')>"

# JavaScript Protocol
curl "http://example.com/?url=javascript:alert('xss')"
```

### Path Traversal Tests

```bash
curl "http://example.com/../../../etc/passwd"
curl "http://example.com/..%2F..%2F..%2Fetc/passwd"
```

---

## Monitoring and Logging

### CloudWatch Metrics

| Metric | Description |
|--------|-------------|
| `BlockedRequests` | Number of blocked requests |
| `AllowedRequests` | Number of allowed requests |
| `CountedRequests` | Number of counted requests |
| `PassedRequests` | Requests that passed all rules |

### Enable Logging

```bash
aws wafv2 put-logging-configuration \
    --web-acl-arn "arn:aws:wafv2:..." \
    --logging-configuration LogDestinationConfigs=["arn:aws:s3:::my-waf-logs"]
```

---

## Best Practices Checklist

- [ ] Start with COUNT mode before BLOCK mode
- [ ] Use AWS Managed Rule Groups as baseline
- [ ] Implement rate limiting for all public endpoints
- [ ] Enable logging to S3 or CloudWatch
- [ ] Regular review of blocked requests
- [ ] Test with real attack patterns
- [ ] Document all custom rules
- [ ] Use Infrastructure as Code (CloudFormation/Terraform)
- [ ] Set up CloudWatch alarms for anomalies
- [ ] Regular security audits

---

## Pricing (2024)

| Item | Cost |
|------|------|
| Web ACL | $5.00/month |
| Rule | $1.00/month |
| Request | $0.60/million |
| Managed Rules | Varies (some free) |

**Free Tier:**
- 1 Web ACL
- 1,500 rules
- 10 million requests/month (first 12 months)

---

## Common Issues and Solutions

### Issue: Too Many False Positives

**Solution:**
1. Switch rules to COUNT mode
2. Analyze logs in CloudWatch
3. Add exceptions for legitimate traffic
4. Gradually enable BLOCK mode

### Issue: Legitimate Traffic Blocked

**Solution:**
1. Check CloudWatch logs for blocked IPs
2. Add IPs to allowlist
3. Adjust rule sensitivity
4. Use CAPTCHA action instead of BLOCK

### Issue: WAF Not Blocking Attacks

**Solution:**
1. Verify Web ACL is associated with resource
2. Check rule priority order
3. Ensure rules are in BLOCK mode
4. Test with curl or browser developer tools

---

## Resources

- [AWS WAF Documentation](https://docs.aws.amazon.com/waf/)
- [AWS WAF Security Automations](https://aws.amazon.com/solutions/implementations/aws-waf-security-automations/)
- [OWASP Testing Guide](https://owasp.org/www-project-web-security-testing-guide/)
- [AWS WAF Bot Control](https://docs.aws.amazon.com/waf/latest/developerguide/waf-bot-control.html)
