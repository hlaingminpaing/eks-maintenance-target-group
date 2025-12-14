# Test Lambda Function with ALB Event
# This script tests the Lambda function with a proper ALB event format

Write-Host "===================================" -ForegroundColor Cyan
Write-Host "Testing Lambda Function" -ForegroundColor Cyan
Write-Host "===================================" -ForegroundColor Cyan
Write-Host ""

# Get Lambda function name
$functionName = terraform output -raw lambda_function_name

if (-not $functionName) {
    Write-Host "❌ Could not get Lambda function name" -ForegroundColor Red
    exit 1
}

Write-Host "Lambda Function: $functionName" -ForegroundColor Green
Write-Host ""

# Test with ALB event
Write-Host "Testing with ALB event format..." -ForegroundColor Yellow
aws lambda invoke `
  --function-name $functionName `
  --payload file://test-events/alb-test-event.json `
  --region ap-southeast-7 `
  --cli-binary-format raw-in-base64-out `
  response.json

Write-Host ""

if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ Lambda invocation successful!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Response:" -ForegroundColor Cyan
    Get-Content response.json | ConvertFrom-Json | ConvertTo-Json -Depth 10
    Write-Host ""
    
    # Check if response has correct format
    $response = Get-Content response.json | ConvertFrom-Json
    
    if ($response.statusCode) {
        Write-Host "✅ Status Code: $($response.statusCode)" -ForegroundColor Green
    } else {
        Write-Host "❌ Missing statusCode in response" -ForegroundColor Red
    }
    
    if ($response.headers) {
        Write-Host "✅ Headers present" -ForegroundColor Green
    } else {
        Write-Host "❌ Missing headers in response" -ForegroundColor Red
    }
    
    if ($response.body) {
        Write-Host "✅ Body present" -ForegroundColor Green
        
        # Save HTML to file for viewing
        $response.body | Out-File -FilePath "maintenance-page.html" -Encoding UTF8
        Write-Host ""
        Write-Host "💾 HTML saved to maintenance-page.html" -ForegroundColor Cyan
        Write-Host "   Open this file in a browser to see the maintenance page" -ForegroundColor White
    } else {
        Write-Host "❌ Missing body in response" -ForegroundColor Red
    }
} else {
    Write-Host "❌ Lambda invocation failed!" -ForegroundColor Red
    Write-Host ""
    Write-Host "Error details:" -ForegroundColor Red
    Get-Content response.json
}

Write-Host ""
Write-Host "===================================" -ForegroundColor Cyan
Write-Host "Checking Lambda Logs" -ForegroundColor Cyan
Write-Host "===================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "Recent logs (last 5 minutes):" -ForegroundColor Yellow
aws logs tail "/aws/lambda/$functionName" `
  --since 5m `
  --region ap-southeast-7 `
  --format short

Write-Host ""
Write-Host "For real-time logs, run:" -ForegroundColor Cyan
Write-Host "aws logs tail /aws/lambda/$functionName --follow --region ap-southeast-7" -ForegroundColor White
