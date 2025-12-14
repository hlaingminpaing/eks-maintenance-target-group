# Helper script to get important information after deployment

Write-Host "===================================" -ForegroundColor Cyan
Write-Host "Maintenance Infrastructure Info" -ForegroundColor Cyan
Write-Host "===================================" -ForegroundColor Cyan
Write-Host ""

# Check if Terraform state exists
if (-not (Test-Path "terraform.tfstate")) {
    Write-Host "❌ No Terraform state found. Please run deployment first." -ForegroundColor Red
    Write-Host ""
    Write-Host "Run: .\deploy.ps1" -ForegroundColor Yellow
    exit 1
}

Write-Host "📊 Resource Information:" -ForegroundColor Green
Write-Host ""

Write-Host "1. New ALB DNS Name:" -ForegroundColor Yellow
$albDns = terraform output -raw alb_dns_name
Write-Host "   $albDns" -ForegroundColor White
Write-Host ""

Write-Host "2. Target Group ARN (for existing ALB):" -ForegroundColor Yellow
$tgArn = terraform output -raw target_group_arn
Write-Host "   $tgArn" -ForegroundColor White
Write-Host ""

Write-Host "3. Lambda Function Name:" -ForegroundColor Yellow
$lambdaName = terraform output -raw lambda_function_name
Write-Host "   $lambdaName" -ForegroundColor White
Write-Host ""

Write-Host "===================================" -ForegroundColor Cyan
Write-Host "Quick Actions:" -ForegroundColor Cyan
Write-Host "===================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "Test the new ALB:" -ForegroundColor Green
Write-Host "   curl http://$albDns" -ForegroundColor White
Write-Host "   Or visit: http://$albDns in your browser" -ForegroundColor White
Write-Host ""

Write-Host "Test Lambda function:" -ForegroundColor Green
Write-Host "   aws lambda invoke --function-name $lambdaName --region ap-southeast-7 response.json" -ForegroundColor White
Write-Host ""

Write-Host "Attach to existing ALB (AWS CLI):" -ForegroundColor Green
Write-Host "   aws elbv2 modify-listener \" -ForegroundColor White
Write-Host "     --listener-arn YOUR_EXISTING_LISTENER_ARN \" -ForegroundColor White
Write-Host "     --default-actions Type=forward,TargetGroupArn=$tgArn \" -ForegroundColor White
Write-Host "     --region ap-southeast-7" -ForegroundColor White
Write-Host ""

Write-Host "===================================" -ForegroundColor Cyan
Write-Host "Copy Target Group ARN to clipboard:" -ForegroundColor Cyan
Write-Host "===================================" -ForegroundColor Cyan
$copyChoice = Read-Host "Copy Target Group ARN to clipboard? (y/n)"

if ($copyChoice -eq "y" -or $copyChoice -eq "Y") {
    $tgArn | Set-Clipboard
    Write-Host "✅ Target Group ARN copied to clipboard!" -ForegroundColor Green
}

Write-Host ""
Write-Host "For detailed instructions, see QUICK_START.md" -ForegroundColor Yellow
