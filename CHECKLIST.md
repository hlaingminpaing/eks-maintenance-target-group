# Deployment Checklist

Use this checklist to ensure a smooth deployment and configuration.

## Pre-Deployment Checklist

- [ ] AWS CLI is installed and configured
- [ ] Terraform is installed (version >= 1.0)
- [ ] AWS credentials are configured for ap-southeast-7 region
- [ ] You have permissions to create:
  - [ ] Application Load Balancers
  - [ ] Lambda functions
  - [ ] IAM roles
  - [ ] Security groups
  - [ ] Target groups
- [ ] You know the ARN of your existing ALB listener

## Deployment Steps

### 1. Initialize and Validate
- [ ] Run `terraform init`
- [ ] Run `terraform validate`
- [ ] Review the configuration files

### 2. Customize (Optional)
- [ ] Copy `terraform.tfvars.example` to `terraform.tfvars`
- [ ] Edit `terraform.tfvars` to customize:
  - [ ] Project name
  - [ ] Maintenance message
  - [ ] Environment name
- [ ] Edit `lambda/maintenance.py` if you want custom HTML/CSS

### 3. Deploy Infrastructure
- [ ] Run `terraform plan` and review the changes
- [ ] Run `terraform apply` to create resources
- [ ] Wait for deployment to complete
- [ ] Note any errors and resolve them

### 4. Verify Deployment
- [ ] Run `terraform output` to see all outputs
- [ ] Copy the `target_group_arn` value
- [ ] Copy the `alb_dns_name` value
- [ ] Verify all resources were created in AWS Console

### 5. Test New ALB
- [ ] Visit the new ALB DNS name in browser
- [ ] Verify you see the maintenance page
- [ ] Check that the page displays correctly
- [ ] Test on mobile devices (responsive design)

### 6. Test Lambda Function
- [ ] Run Lambda invoke command:
  ```bash
  aws lambda invoke \
    --function-name <lambda-name> \
    --region ap-southeast-7 \
    response.json
  ```
- [ ] Check `response.json` for correct response
- [ ] Verify CloudWatch logs are being created

### 7. Attach to Existing ALB

#### Option A: AWS Console
- [ ] Navigate to EC2 → Load Balancers
- [ ] Select your existing ALB
- [ ] Go to Listeners tab
- [ ] Click "View/edit rules" on your listener
- [ ] Add a new rule or modify default action
- [ ] Select "Forward to" → Choose the Lambda target group
- [ ] Set appropriate priority
- [ ] Save changes

#### Option B: AWS CLI
- [ ] Get your existing listener ARN
- [ ] Get the target group ARN from Terraform output
- [ ] Run the modify-listener command:
  ```bash
  aws elbv2 modify-listener \
    --listener-arn <YOUR_LISTENER_ARN> \
    --default-actions Type=forward,TargetGroupArn=<TG_ARN> \
    --region ap-southeast-7
  ```
- [ ] Verify the command succeeded

### 8. Test Existing ALB
- [ ] Visit your existing ALB URL
- [ ] Verify you see the maintenance page
- [ ] Test different paths/routes
- [ ] Verify the page loads quickly
- [ ] Check browser console for errors

### 9. Document Configuration
- [ ] Save the target group ARN for future reference
- [ ] Document the listener ARN you modified
- [ ] Save the original target group ARN (for reverting)
- [ ] Create a runbook for enabling/disabling maintenance mode

## Post-Deployment Checklist

### Monitoring Setup
- [ ] Set up CloudWatch alarms for Lambda errors
- [ ] Monitor ALB target group health
- [ ] Set up logging for ALB access logs (optional)
- [ ] Create dashboard for maintenance mode metrics

### Documentation
- [ ] Document the deployment in your team wiki
- [ ] Share the target group ARN with your team
- [ ] Create a procedure for enabling maintenance mode
- [ ] Create a procedure for disabling maintenance mode

### Testing Scenarios
- [ ] Test enabling maintenance mode
- [ ] Test disabling maintenance mode
- [ ] Test with high traffic (load testing)
- [ ] Test failover scenarios
- [ ] Verify cache headers prevent caching

## Maintenance Mode Operations

### To Enable Maintenance Mode
- [ ] Notify your team
- [ ] Modify ALB listener to use Lambda target group
- [ ] Verify maintenance page is showing
- [ ] Monitor CloudWatch logs
- [ ] Confirm with stakeholders

### To Disable Maintenance Mode
- [ ] Notify your team
- [ ] Modify ALB listener to use original target group
- [ ] Verify application is accessible
- [ ] Monitor application health
- [ ] Confirm with stakeholders

## Troubleshooting Checklist

### If deployment fails:
- [ ] Check Terraform error messages
- [ ] Verify AWS credentials and permissions
- [ ] Check if resources already exist
- [ ] Verify region is correct (ap-southeast-7)
- [ ] Check AWS service quotas

### If maintenance page doesn't show:
- [ ] Verify target group is attached to ALB
- [ ] Check listener rules and priority
- [ ] Test Lambda function directly
- [ ] Check CloudWatch logs for errors
- [ ] Verify security group rules

### If you get 502 errors:
- [ ] Check Lambda function logs in CloudWatch
- [ ] Verify Lambda has correct permissions
- [ ] Test Lambda function directly
- [ ] Check Lambda timeout settings
- [ ] Verify Lambda response format

### If target group shows unhealthy:
- [ ] Remember: Lambda target groups don't show traditional health
- [ ] Test Lambda function directly
- [ ] Check Lambda permissions
- [ ] Verify target group configuration

## Cleanup Checklist

### Before Destroying Resources
- [ ] Detach target group from existing ALB
- [ ] Verify no traffic is using the Lambda target group
- [ ] Backup any important logs
- [ ] Document any custom configurations

### Destroy Resources
- [ ] Run `terraform plan -destroy` to preview
- [ ] Run `terraform destroy` to remove resources
- [ ] Verify all resources are deleted in AWS Console
- [ ] Remove local Terraform state files (if needed)

## Security Checklist

- [ ] Review IAM role permissions
- [ ] Verify security group rules are appropriate
- [ ] Consider adding WAF rules (optional)
- [ ] Review CloudWatch log retention settings
- [ ] Ensure no sensitive data in Lambda code
- [ ] Consider adding SSL/TLS certificate for HTTPS

## Cost Optimization

- [ ] Review Lambda invocation costs
- [ ] Monitor ALB usage and costs
- [ ] Set up cost alerts in AWS Budgets
- [ ] Consider reserved capacity if needed
- [ ] Review CloudWatch log retention (currently 7 days)

## Compliance & Governance

- [ ] Tag all resources appropriately
- [ ] Document in CMDB/asset inventory
- [ ] Update architecture diagrams
- [ ] Inform security team
- [ ] Update disaster recovery plans

## Regular Maintenance

### Monthly
- [ ] Review CloudWatch logs for errors
- [ ] Check Lambda function performance
- [ ] Review ALB metrics
- [ ] Update maintenance message if needed

### Quarterly
- [ ] Review and update Lambda function code
- [ ] Update Terraform providers
- [ ] Review security group rules
- [ ] Test maintenance mode activation

### Annually
- [ ] Review entire infrastructure
- [ ] Update documentation
- [ ] Conduct disaster recovery test
- [ ] Review costs and optimization opportunities

---

## Quick Reference Commands

```powershell
# Deploy
.\deploy.ps1

# Get info
.\get-info.ps1

# Validate
terraform validate

# Plan
terraform plan

# Apply
terraform apply

# Outputs
terraform output

# Destroy
terraform destroy

# Test Lambda
aws lambda invoke --function-name <name> --region ap-southeast-7 response.json

# View logs
aws logs tail /aws/lambda/<function-name> --follow --region ap-southeast-7
```

---

**Status Tracking:**
- Deployment Date: _______________
- Deployed By: _______________
- Target Group ARN: _______________
- Existing ALB Listener ARN: _______________
- Original Target Group ARN: _______________
- Last Tested: _______________
