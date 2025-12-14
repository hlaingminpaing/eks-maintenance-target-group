#!/bin/bash

# Quick Start Script for EKS Maintenance Infrastructure
# This script helps you deploy the maintenance infrastructure

set -e

echo "==================================="
echo "EKS Maintenance Infrastructure Setup"
echo "==================================="
echo ""

# Check if Terraform is installed
if ! command -v terraform &> /dev/null; then
    echo "❌ Terraform is not installed. Please install Terraform first."
    exit 1
fi

echo "✅ Terraform is installed"

# Check if AWS CLI is installed
if ! command -v aws &> /dev/null; then
    echo "❌ AWS CLI is not installed. Please install AWS CLI first."
    exit 1
fi

echo "✅ AWS CLI is installed"

# Check AWS credentials
if ! aws sts get-caller-identity &> /dev/null; then
    echo "❌ AWS credentials are not configured. Please configure AWS CLI first."
    exit 1
fi

echo "✅ AWS credentials are configured"
echo ""

# Initialize Terraform
echo "📦 Initializing Terraform..."
terraform init

echo ""
echo "📋 Planning infrastructure..."
terraform plan -out=tfplan

echo ""
read -p "Do you want to apply this plan? (yes/no): " confirm

if [ "$confirm" = "yes" ]; then
    echo ""
    echo "🚀 Applying infrastructure..."
    terraform apply tfplan
    
    echo ""
    echo "==================================="
    echo "✅ Deployment Complete!"
    echo "==================================="
    echo ""
    echo "📊 Important Outputs:"
    echo ""
    echo "New ALB DNS Name:"
    terraform output alb_dns_name
    echo ""
    echo "Target Group ARN (use this to attach to existing ALB):"
    terraform output target_group_arn
    echo ""
    echo "Lambda Function Name:"
    terraform output lambda_function_name
    echo ""
    echo "==================================="
    echo "Next Steps:"
    echo "==================================="
    echo "1. Test the new ALB by visiting the DNS name above"
    echo "2. Use the Target Group ARN to attach to your existing ALB"
    echo "3. See README.md for detailed instructions"
    echo ""
else
    echo "❌ Deployment cancelled"
    rm -f tfplan
fi
