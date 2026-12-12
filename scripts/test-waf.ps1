# AWS WAF Demo - Test WAF Rules (PowerShell)
# This script tests various attack patterns against your WAF-protected application

param(
    [string]$ConfigPath = "..\config\deployment-config.ps1"
)

$ErrorActionPreference = "Continue"

# Load configuration
$configFile = Join-Path $PSScriptRoot $ConfigPath
if (Test-Path $configFile) {
    . $configFile
} else {
    Write-Host "ERROR: Configuration file not found: $configFile"
    Write-Host "Please run deploy.ps1 first"
    exit 1
}

Write-Host "=========================================="
Write-Host "Testing AWS WAF Rules"
Write-Host "=========================================="
Write-Host ""
Write-Host "Target: http://$AlbDnsName"
Write-Host ""

function Test-Request {
    param(
        [string]$TestName,
        [string]$Url,
        [string]$Description
    )
    
    Write-Host "----------------------------------------"
    Write-Host "Test: $TestName"
    Write-Host "Description: $Description"
    Write-Host "URL: $Url"
    Write-Host ""
    
    try {
        $response = Invoke-WebRequest -Uri $Url -Method Get -TimeoutSec 10 -UseBasicParsing
        $statusCode = $response.StatusCode
        
        if ($statusCode -eq 200) {
            Write-Host "⚠️ ALLOWED (HTTP $statusCode)" -ForegroundColor Yellow
        } elseif ($statusCode -eq 403) {
            Write-Host "✅ BLOCKED (HTTP $statusCode) - WAF is working!" -ForegroundColor Green
        } else {
            Write-Host "❓ Response: HTTP $statusCode"
        }
    } catch {
        $statusCode = $_.Exception.Response.StatusCode.value__
        if ($statusCode -eq 403) {
            Write-Host "✅ BLOCKED (HTTP 403) - WAF is working!" -ForegroundColor Green
        } else {
            Write-Host "❓ Error: $_"
        }
    }
    Write-Host ""
}

# Test 1: Normal Request
Write-Host "=========================================="
Write-Host "TEST 1: Normal Traffic (Should Pass)"
Write-Host "=========================================="
Test-Request -TestName "Normal Request" -Url "http://$AlbDnsName/" -Description "Regular HTTP request to the homepage"

# Test 2: SQL Injection
Write-Host "=========================================="
Write-Host "TEST 2: SQL Injection Attack"
Write-Host "=========================================="
Test-Request -TestName "SQL Injection - Basic" `
    -Url "http://$AlbDnsName/?id=1%20OR%201=1" `
    -Description "Basic SQL injection in query parameter"

Test-Request -TestName "SQL Injection - Union" `
    -Url "http://$AlbDnsName/?id=1%20UNION%20SELECT%20*%20FROM%20users" `
    -Description "UNION-based SQL injection"

# Test 3: Cross-Site Scripting (XSS)
Write-Host "=========================================="
Write-Host "TEST 3: Cross-Site Scripting (XSS)"
Write-Host "=========================================="
Test-Request -TestName "XSS - Script Tag" `
    -Url "http://$AlbDnsName/?search=<script>alert('xss')</script>" `
    -Description "Basic XSS with script tag"

Test-Request -TestName "XSS - Event Handler" `
    -Url "http://$AlbDnsName/?search=<img%20src=x%20onerror=alert('xss')>" `
    -Description "XSS via event handler"

# Test 4: Path Traversal
Write-Host "=========================================="
Write-Host "TEST 4: Path Traversal Attack"
Write-Host "=========================================="
Test-Request -TestName "Path Traversal" `
    -Url "http://$AlbDnsName/../../../etc/passwd" `
    -Description "Attempt to access system files"

# Test 5: Command Injection
Write-Host "=========================================="
Write-Host "TEST 5: Command Injection"
Write-Host "=========================================="
Test-Request -TestName "Command Injection" `
    -Url "http://$AlbDnsName/?cmd=;cat%20/etc/passwd" `
    -Description "OS command injection attempt"

Write-Host "=========================================="
Write-Host "Testing Complete!"
Write-Host "=========================================="
Write-Host ""
Write-Host "Summary:"
Write-Host "  - Normal traffic should be ALLOWED"
Write-Host "  - SQL Injection attacks should be BLOCKED"
Write-Host "  - XSS attacks should be BLOCKED"
Write-Host "  - Path traversal should be BLOCKED"
Write-Host "  - Command injection should be BLOCKED"
Write-Host ""
Write-Host "Check CloudWatch metrics for WAF activity:"
Write-Host "  AWS Console > WAF & Shield > Web ACLs > waf-demo-web-acl"
