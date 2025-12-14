# EKS Maintenance Infrastructure

This Terraform configuration creates a maintenance infrastructure in AWS **ap-southeast-7** region with an Application Load Balancer, Lambda Target Group, and Python Lambda Function that returns a beautiful maintenance page.

## 🎯 Overview

### What You Get

```
📦 Resources Created:
├── 🌐 Application Load Balancer (for testing)
├── 🎯 Lambda Target Group (attach this to your existing ALB)
├── ⚡ Python Lambda Function (returns maintenance page)
├── 🔒 Security Group (HTTP/HTTPS access)
├── 👤 IAM Role (Lambda execution)
└── 📊 CloudWatch Logs (Lambda logging)
```

### Key Features ✅

1. ✅ **New ALB** in ap-southeast-7 region - Created separately for testing
2. ✅ **Target Group** for Lambda - Pre-configured and ready
3. ✅ **Lambda Function** in Python - Returns beautiful maintenance page
4. ✅ **Lambda attached to Target Group** - No manual configuration needed
5. ✅ **Target Group ready for existing ALB** - You attach it manually when needed
6. ✅ **Beautiful maintenance message** - "We'll be back soon!" with responsive HTML

### Architecture

**What's Automatically Connected:**
```
New ALB → Lambda Target Group → Lambda Function
   ↓
(For testing only)
```

**What You Connect Manually:**
```
Your Existing ALB → Lambda Target Group → Lambda Function
                         ↑
                    (You attach this)
```

**Why This Design?**
- **New ALB** - Safely test the maintenance page
- **Separate Target Group** - Can attach to ANY ALB (new or existing)
- **Lambda Pre-attached** - No manual Lambda configuration
- **Manual ALB Attachment** - You control when to enable maintenance mode

## 📋 Prerequisites

- Terraform >= 1.0
- AWS CLI configured with appropriate credentials
- Access to ap-southeast-7 region
- Permissions to create ALB, Lambda, IAM roles, Security Groups

## 🚀 Quick Start (3 Steps)

### Step 1: Deploy Everything

**Using Deployment Script (Recommended):**
```powershell
# Windows PowerShell
.\deploy.ps1
```

**Or Manually:**
```bash
# Initialize Terraform
terraform init

# Review the plan
terraform plan

# Deploy
terraform apply
```

### Step 2: Get the Target Group ARN

**Using Helper Script:**
```powershell
.\get-info.ps1
```

**Or Manually:**
```bash
terraform output target_group_arn
```

### Step 3: Attach to Your Existing ALB

**Option A: AWS Console**
1. Go to **EC2** → **Load Balancers** → Select **Your Existing ALB**
2. Click **"Listeners"** tab
3. Click **"View/edit rules"**
4. Add a rule to forward to the Lambda target group
5. Done! 🎉

**Option B: AWS CLI**
```bash
# Get the target group ARN
TG_ARN=$(terraform output -raw target_group_arn)

# Modify your existing ALB listener
aws elbv2 modify-listener \
  --listener-arn <YOUR_EXISTING_LISTENER_ARN> \
  --default-actions Type=forward,TargetGroupArn=$TG_ARN \
  --region ap-southeast-7
```

**Option C: Terraform (if managing existing ALB with Terraform)**
```hcl
resource "aws_lb_listener_rule" "maintenance" {
  listener_arn = "<YOUR_EXISTING_LISTENER_ARN>"
  priority     = 100

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.lambda_tg.arn
  }

  condition {
    path_pattern {
      values = ["/*"]
    }
  }
}
```

## 🎨 The Maintenance Page

Your Lambda function returns a beautiful, responsive HTML page with:

- 🎨 **Purple gradient background** (#667eea to #764ba2)
- 🔧 **Animated wrench icon**
- 📝 **"Under Maintenance" heading**
- 💬 **Customizable message**
- ⏳ **Animated loading spinner**
- 📱 **Responsive design** (mobile-friendly)
- 🚫 **HTTP 503 status** (proper maintenance status)
- ⚡ **No-cache headers** (always fresh)

## 📁 File Structure

```
eks-maintenance/
│
├── 📄 Terraform Files
│   ├── main.tf                    # ALB and target group configuration
│   ├── lambda.tf                  # Lambda function and IAM configuration
│   ├── variables.tf               # Input variables
│   ├── outputs.tf                 # Output values
│   └── terraform.tfvars.example   # Example configuration
│
├── 🐍 Lambda Code
│   └── lambda/
│       └── maintenance.py         # Python Lambda function code
│
├── 🚀 Deployment Scripts
│   ├── deploy.ps1                 # Windows deployment script
│   ├── deploy.sh                  # Linux/Mac deployment script
│   ├── get-info.ps1              # Get deployment info
│   └── test-lambda.ps1           # Test Lambda function
│
├── 🧪 Test Files
│   └── test-events/
│       └── alb-test-event.json   # ALB test event
│
├── 📚 Documentation
│   ├── README.md                  # This file
│   ├── FIX_SUMMARY.md            # Lambda fix documentation
│   ├── ARCHITECTURE.md           # Architecture diagrams
│   └── CHECKLIST.md              # Deployment checklist
│
└── ⚙️ Configuration
    ├── .gitignore                 # Git ignore rules
    └── .terraform.lock.hcl        # Terraform lock file
```

## 🔧 Configuration

### Variables

Edit `terraform.tfvars` to customize:

```hcl
# AWS Configuration
aws_region = "ap-southeast-7"

# Project Configuration
project_name = "maintenance"
environment  = "production"

# Maintenance Message
maintenance_message = "We'll be back soon! Our site is currently undergoing scheduled maintenance."
```

### Customization Options

**Change Maintenance Message:**
```hcl
# In terraform.tfvars
maintenance_message = "We're upgrading our systems. Back in 2 hours!"
```

**Change HTML/CSS:**
Edit `lambda/maintenance.py` and modify the `html_content` section.

**Change Project Name:**
```hcl
# In terraform.tfvars
project_name = "my-maintenance"
```

## 🧪 Testing

### Test 1: Lambda Function with Test Script

```powershell
# Run the test script
.\test-lambda.ps1
```

This will:
- ✅ Invoke Lambda with proper ALB event format
- ✅ Show the response (statusCode, headers, body)
- ✅ Save HTML to `maintenance-page.html`
- ✅ Display CloudWatch logs

### Test 2: Lambda Function in AWS Console

1. Go to **AWS Console** → **Lambda** → `maintenance-maintenance-function`
2. Click **"Test"** tab
3. Create new event with name `alb-test`
4. Use the JSON from `test-events/alb-test-event.json`
5. Click **"Test"** button
6. Verify response has statusCode 503

### Test 3: Lambda Function with AWS CLI

```bash
# Invoke the Lambda
aws lambda invoke \
  --function-name $(terraform output -raw lambda_function_name) \
  --payload file://test-events/alb-test-event.json \
  --region ap-southeast-7 \
  --cli-binary-format raw-in-base64-out \
  response.json

# View the response
cat response.json
```

### Test 4: New ALB (Created by Terraform)

```bash
# Get the ALB DNS name
terraform output alb_dns_name

# Test with curl
curl http://<alb-dns-name>

# Or visit in browser
```

### Test 5: Your Existing ALB (After Attachment)

```bash
# Visit your existing ALB
curl http://your-existing-alb.ap-southeast-7.elb.amazonaws.com
```

## 📊 Outputs

After deployment, you'll get these important outputs:

| Output | Description | Usage |
|--------|-------------|-------|
| `alb_dns_name` | DNS name of the new ALB | Test the maintenance page |
| `target_group_arn` | **ARN of Lambda target group** | **Attach to your existing ALB** |
| `lambda_function_name` | Name of Lambda function | Testing and debugging |
| `lambda_function_arn` | ARN of Lambda function | Reference in other configs |
| `security_group_id` | ID of ALB security group | Network configuration |
| `alb_arn` | ARN of the new ALB | Reference |

**Get all outputs:**
```bash
terraform output
```

**Get specific output:**
```bash
terraform output target_group_arn
```

## 🔄 Maintenance Mode Operations

### Enable Maintenance Mode

**Method 1: Modify Listener Default Action**
```bash
aws elbv2 modify-listener \
  --listener-arn $EXISTING_LISTENER_ARN \
  --default-actions Type=forward,TargetGroupArn=$LAMBDA_TG_ARN \
  --region ap-southeast-7
```

**Method 2: Add High-Priority Rule**
```bash
aws elbv2 create-rule \
  --listener-arn $EXISTING_LISTENER_ARN \
  --priority 1 \
  --conditions Field=path-pattern,Values='/*' \
  --actions Type=forward,TargetGroupArn=$LAMBDA_TG_ARN \
  --region ap-southeast-7
```

### Disable Maintenance Mode

**Method 1: Revert Listener**
```bash
aws elbv2 modify-listener \
  --listener-arn $EXISTING_LISTENER_ARN \
  --default-actions Type=forward,TargetGroupArn=$ORIGINAL_TG_ARN \
  --region ap-southeast-7
```

**Method 2: Delete the Rule**
```bash
aws elbv2 delete-rule \
  --rule-arn $MAINTENANCE_RULE_ARN \
  --region ap-southeast-7
```

## 📈 Monitoring & Debugging

### View Lambda Logs

**Real-time logs:**
```bash
aws logs tail /aws/lambda/$(terraform output -raw lambda_function_name) \
  --follow \
  --region ap-southeast-7
```

**Last 10 minutes:**
```bash
aws logs tail /aws/lambda/$(terraform output -raw lambda_function_name) \
  --since 10m \
  --region ap-southeast-7
```

**Filter for errors:**
```bash
aws logs tail /aws/lambda/$(terraform output -raw lambda_function_name) \
  --since 1h \
  --filter-pattern "ERROR" \
  --region ap-southeast-7
```

### Check Target Group Health

```bash
aws elbv2 describe-target-health \
  --target-group-arn $(terraform output -raw target_group_arn) \
  --region ap-southeast-7
```

**Note:** Lambda target groups don't show traditional health checks. This is normal.

### View ALB Metrics

- Go to **CloudWatch** → **Metrics** → **ApplicationELB**
- Select your ALB
- View request count, response times, error rates

## 🔍 Troubleshooting

### Problem: 502 Bad Gateway

**Cause:** Lambda function error or incorrect response format

**Solution:**
1. Test Lambda directly: `.\test-lambda.ps1`
2. Check CloudWatch logs for errors
3. Verify Lambda returns proper ALB response format
4. Check Lambda permissions

### Problem: Can't find the target group

**Solution:**
- Verify you're in ap-southeast-7 region
- Check target group name matches your `project_name`
- Run: `terraform output target_group_arn`

### Problem: Maintenance page not showing

**Solution:**
- Verify target group is attached to ALB listener
- Check listener rules and priority
- Test the new ALB first to verify Lambda works
- Ensure listener is forwarding to correct target group

### Problem: Target group shows "unhealthy"

**Solution:**
- Lambda target groups don't show traditional health checks
- This is **normal** for Lambda targets
- Test by invoking Lambda directly

### Problem: Lambda timeout

**Solution:**
- Increase timeout in `lambda.tf` (currently 30 seconds)
- Check CloudWatch logs for execution time

## 🔒 Security Considerations

**What's Secure:**
- ✅ Lambda has minimal IAM permissions (only CloudWatch Logs)
- ✅ Security group only allows HTTP/HTTPS
- ✅ No sensitive data in Lambda code
- ✅ Proper cache headers prevent caching

**Consider Adding:**
- ⚠️ SSL/TLS certificate for HTTPS
- ⚠️ WAF rules for additional protection
- ⚠️ VPC configuration if needed
- ⚠️ Enhanced monitoring and alerting

## 💰 Cost Estimate

**Monthly costs (approximate):**
- ALB: ~$16-25/month (depends on usage)
- Lambda: ~$0.20/month (1M requests free tier)
- CloudWatch Logs: ~$0.50/month (7 days retention)
- **Total: ~$17-26/month**

**Cost Optimization:**
- Most cost is the ALB
- If you only use the target group with your existing ALB, you can destroy the new ALB to save costs:
  ```bash
  terraform destroy -target=aws_lb.maintenance_alb
  ```

## ✅ Best Practices

1. **Test First** - Always test with the new ALB before attaching to production
2. **Document** - Save the target group ARN and listener ARN
3. **Monitor** - Set up CloudWatch alarms for Lambda errors
4. **Backup** - Save your original target group ARN for quick rollback
5. **Communicate** - Notify your team before enabling maintenance mode
6. **Version Control** - Commit all Terraform files to Git

## 💡 Common Use Cases

### Use Case 1: Scheduled Maintenance
```bash
# Before maintenance window
aws elbv2 modify-listener --listener-arn $ARN --default-actions Type=forward,TargetGroupArn=$LAMBDA_TG

# After maintenance
aws elbv2 modify-listener --listener-arn $ARN --default-actions Type=forward,TargetGroupArn=$APP_TG
```

### Use Case 2: Emergency Maintenance
Keep the target group ARN handy for quick activation during incidents.

### Use Case 3: Gradual Rollout
Use weighted target groups to show maintenance to a percentage of users.

### Use Case 4: Path-Based Maintenance
Show maintenance only for specific paths while keeping others active.

## 🗑️ Cleanup

When you're done or want to remove everything:

```bash
# 1. First, detach from your existing ALB (via console or CLI)

# 2. Then destroy Terraform resources
terraform destroy

# 3. Verify in AWS Console that everything is deleted
```

## 📚 Additional Resources

### AWS Documentation
- [Application Load Balancer](https://docs.aws.amazon.com/elasticloadbalancing/latest/application/)
- [Lambda with ALB](https://docs.aws.amazon.com/lambda/latest/dg/services-alb.html)
- [Target Groups](https://docs.aws.amazon.com/elasticloadbalancing/latest/application/load-balancer-target-groups.html)

### Terraform Documentation
- [AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [ALB Resources](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb)
- [Lambda Resources](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lambda_function)

## 🎯 Quick Commands Reference

```powershell
# Deploy
.\deploy.ps1

# Get deployment info
.\get-info.ps1

# Test Lambda
.\test-lambda.ps1

# View maintenance page
Start-Process maintenance-page.html

# Get target group ARN
terraform output target_group_arn

# Get ALB DNS
terraform output alb_dns_name

# View logs
aws logs tail /aws/lambda/maintenance-maintenance-function --follow --region ap-southeast-7

# Test ALB
curl http://$(terraform output -raw alb_dns_name)

# Validate Terraform
terraform validate

# Format Terraform files
terraform fmt

# Destroy resources
terraform destroy
```

## 📝 Summary

**You now have:**
- ✅ A new ALB for testing (ap-southeast-7)
- ✅ A Lambda target group (ready to attach)
- ✅ A Python Lambda function (returns beautiful maintenance page)
- ✅ All pre-configured and tested
- ✅ Complete documentation
- ✅ Helper scripts for deployment

**What you need to do:**
1. Deploy with `.\deploy.ps1`
2. Get the target group ARN with `.\get-info.ps1`
3. Attach it to your existing ALB
4. Test and enjoy! 🎉

---

**Ready to start?** Run `.\deploy.ps1` now!
