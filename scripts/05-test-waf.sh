#!/bin/bash
#
# AWS WAF Demo - Step 5: Test WAF Rules
# This script tests various attack patterns against your WAF-protected application
#

set -e

# Load network configuration
source ../config/network-config.env

echo "=========================================="
echo "Step 5: Testing AWS WAF Rules"
echo "=========================================="
echo ""
echo "Target: http://$ALB_DNS_NAME"
echo ""

# Function to test and display results
test_request() {
    local test_name="$1"
    local url="$2"
    local description="$3"
    
    echo "----------------------------------------"
    echo "Test: $test_name"
    echo "Description: $description"
    echo "URL: $url"
    echo ""
    
    HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" "$url" || echo "000")
    
    if [ "$HTTP_CODE" == "403" ]; then
        echo "✅ BLOCKED (HTTP 403) - WAF is working!"
    elif [ "$HTTP_CODE" == "200" ]; then
        echo "⚠️ ALLOWED (HTTP 200)"
    else
        echo "❓ Response: HTTP $HTTP_CODE"
    fi
    echo ""
}

# Test 1: Normal Request
echo "=========================================="
echo "TEST 1: Normal Traffic (Should Pass)"
echo "=========================================="
test_request "Normal Request" \
    "http://$ALB_DNS_NAME/" \
    "Regular HTTP request to the homepage"

# Test 2: SQL Injection
echo "=========================================="
echo "TEST 2: SQL Injection Attack"
echo "=========================================="
test_request "SQL Injection - Basic" \
    "http://$ALB_DNS_NAME/?id=1%20OR%201=1" \
    "Basic SQL injection in query parameter"

test_request "SQL Injection - Union" \
    "http://$ALB_DNS_NAME/?id=1%20UNION%20SELECT%20*%20FROM%20users" \
    "UNION-based SQL injection"

test_request "SQL Injection - Comment" \
    "http://$ALB_DNS_NAME/?id=1';%20DROP%20TABLE%20users;--" \
    "SQL injection with comment"

# Test 3: Cross-Site Scripting (XSS)
echo "=========================================="
echo "TEST 3: Cross-Site Scripting (XSS)"
echo "=========================================="
test_request "XSS - Script Tag" \
    "http://$ALB_DNS_NAME/?search=<script>alert('xss')</script>" \
    "Basic XSS with script tag"

test_request "XSS - Event Handler" \
    "http://$ALB_DNS_NAME/?search=<img%20src=x%20onerror=alert('xss')>" \
    "XSS via event handler"

test_request "XSS - JavaScript Protocol" \
    "http://$ALB_DNS_NAME/?url=javascript:alert('xss')" \
    "XSS via javascript: protocol"

# Test 4: Path Traversal
echo "=========================================="
echo "TEST 4: Path Traversal Attack"
echo "=========================================="
test_request "Path Traversal" \
    "http://$ALB_DNS_NAME/../../../etc/passwd" \
    "Attempt to access system files"

# Test 5: Command Injection
echo "=========================================="
echo "TEST 5: Command Injection"
echo "=========================================="
test_request "Command Injection" \
    "http://$ALB_DNS_NAME/?cmd=;cat%20/etc/passwd" \
    "OS command injection attempt"

# Test 6: Large Payload
echo "=========================================="
echo "TEST 6: Large Body (Size Restriction)"
echo "=========================================="
echo "Sending large payload..."
LARGE_PAYLOAD=$(python3 -c "print('A' * 10000)")
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" -X POST -d "data=$LARGE_PAYLOAD" "http://$ALB_DNS_NAME/" || echo "000")

if [ "$HTTP_CODE" == "413" ] || [ "$HTTP_CODE" == "403" ]; then
    echo "✅ BLOCKED (HTTP $HTTP_CODE) - Large payload blocked"
else
    echo "⚠️ Response: HTTP $HTTP_CODE"
fi

echo ""
echo "=========================================="
echo "Testing Complete!"
echo "=========================================="
echo ""
echo "Summary:"
echo "  - Normal traffic should be ALLOWED"
echo "  - SQL Injection attacks should be BLOCKED"
echo "  - XSS attacks should be BLOCKED"
echo "  - Path traversal should be BLOCKED"
echo "  - Command injection should be BLOCKED"
echo ""
echo "Check CloudWatch metrics for WAF activity:"
echo "  AWS Console > WAF & Shield > Web ACLs > $WEB_ACL_NAME"
