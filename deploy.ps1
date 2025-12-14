# Quick Start Script for EKS Maintenance Infrastructure (PowerShell)
# This script helps you deploy the maintenance infrastructure

Write-Host "===================================" -ForegroundColor Cyan
Write-Host "EKS Maintenance Infrastructure Setup" -ForegroundColor Cyan
Write-Host "===================================" -ForegroundColor Cyan
Write-Host ""

# Check if Terraform is installed
if (-not (Get-Command terraform -ErrorAction SilentlyContinue)) {
    Write-Host "❌ Terraform is not installed. Please install Terraform first." -ForegroundColor Red
    exit 1
}

Write-Host "✅ Terraform is installed" -ForegroundColor Green

# Check if AWS CLI is installed
if (-not (Get-Command aws -ErrorAction SilentlyContinue)) {
    Write-Host "❌ AWS CLI is not installed. Please install AWS CLI first." -ForegroundColor Red
    exit 1
}

Write-Host "✅ AWS CLI is installed" -ForegroundColor Green

# Check AWS credentials
try {
    aws sts get-caller-identity | Out-Null
    Write-Host "✅ AWS credentials are configured" -ForegroundColor Green
} catch {
    Write-Host "❌ AWS credentials are not configured. Please configure AWS CLI first." -ForegroundColor Red
    exit 1
}

Write-Host ""

# Initialize Terraform
Write-Host "📦 Initializing Terraform..." -ForegroundColor Yellow
terraform init

Write-Host ""
Write-Host "📋 Planning infrastructure..." -ForegroundColor Yellow
terraform plan -out=tfplan

Write-Host ""
$confirm = Read-Host "Do you want to apply this plan? (yes/no)"

if ($confirm -eq "yes") {
    Write-Host ""
    Write-Host "🚀 Applying infrastructure..." -ForegroundColor Yellow
    terraform apply tfplan
    
    Write-Host ""
    Write-Host "===================================" -ForegroundColor Green
    Write-Host "✅ Deployment Complete!" -ForegroundColor Green
    Write-Host "===================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "📊 Important Outputs:" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "New ALB DNS Name:" -ForegroundColor Yellow
    terraform output alb_dns_name
    Write-Host ""
    Write-Host "Target Group ARN (use this to attach to existing ALB):" -ForegroundColor Yellow
    terraform output target_group_arn
    Write-Host ""
    Write-Host "Lambda Function Name:" -ForegroundColor Yellow
    terraform output lambda_function_name
    Write-Host ""
    Write-Host "===================================" -ForegroundColor Cyan
    Write-Host "Next Steps:" -ForegroundColor Cyan
    Write-Host "===================================" -ForegroundColor Cyan
    Write-Host "1. Test the new ALB by visiting the DNS name above"
    Write-Host "2. Use the Target Group ARN to attach to your existing ALB"
    Write-Host "3. See README.md for detailed instructions"
    Write-Host ""
} else {
    Write-Host "❌ Deployment cancelled" -ForegroundColor Red
    Remove-Item tfplan -ErrorAction SilentlyContinue
}
