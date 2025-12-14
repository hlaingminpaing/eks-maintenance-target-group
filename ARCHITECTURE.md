# Architecture Diagram

## Overview

```
┌─────────────────────────────────────────────────────────────────────┐
│                         AWS ap-southeast-7                          │
│                                                                     │
│  ┌──────────────────────────────────────────────────────────────┐  │
│  │                    Your Existing ALB                         │  │
│  │                                                              │  │
│  │  ┌──────────────┐                                           │  │
│  │  │   Listener   │                                           │  │
│  │  │   (HTTP/S)   │                                           │  │
│  │  └──────┬───────┘                                           │  │
│  │         │                                                    │  │
│  │         │  (You manually attach)                            │  │
│  │         │                                                    │  │
│  │         ▼                                                    │  │
│  │  ┌──────────────────────────────────────────┐              │  │
│  │  │  Choose Target Group:                    │              │  │
│  │  │  ┌─────────────────────────────────────┐ │              │  │
│  │  │  │ Normal: Your App Target Group       │ │              │  │
│  │  │  └─────────────────────────────────────┘ │              │  │
│  │  │  ┌─────────────────────────────────────┐ │              │  │
│  │  │  │ Maintenance: Lambda Target Group ◄──┼─┼──────────┐   │  │
│  │  │  └─────────────────────────────────────┘ │          │   │  │
│  │  └──────────────────────────────────────────┘          │   │  │
│  └──────────────────────────────────────────────────────────┼───┘  │
│                                                             │      │
│  ┌──────────────────────────────────────────────────────────┼───┐  │
│  │              New ALB (Created by Terraform)              │   │  │
│  │                                                          │   │  │
│  │  ┌──────────────┐                                       │   │  │
│  │  │   Listener   │                                       │   │  │
│  │  │   (HTTP:80)  │                                       │   │  │
│  │  └──────┬───────┘                                       │   │  │
│  │         │                                                │   │  │
│  │         │ (Auto-configured)                             │   │  │
│  │         ▼                                                │   │  │
│  │  ┌─────────────────────────────────────────┐            │   │  │
│  │  │     Lambda Target Group                 │◄───────────┼───┘  │
│  │  │     (Type: lambda)                      │            │      │
│  │  └──────────────┬──────────────────────────┘            │      │
│  │                 │                                        │      │
│  │                 │ (Pre-attached)                         │      │
│  │                 ▼                                        │      │
│  │  ┌─────────────────────────────────────────┐            │      │
│  │  │     Lambda Function                     │            │      │
│  │  │     (Python 3.11)                       │            │      │
│  │  │                                         │            │      │
│  │  │  Returns:                               │            │      │
│  │  │  - HTTP 503 Status                      │            │      │
│  │  │  - Beautiful HTML Maintenance Page      │            │      │
│  │  │  - "We'll be back soon!" message        │            │      │
│  │  └─────────────────────────────────────────┘            │      │
│  └──────────────────────────────────────────────────────────────┘  │
│                                                                     │
│  ┌──────────────────────────────────────────────────────────────┐  │
│  │                    Security Group                            │  │
│  │  - Inbound: HTTP (80), HTTPS (443)                          │  │
│  │  - Outbound: All                                            │  │
│  └──────────────────────────────────────────────────────────────┘  │
│                                                                     │
│  ┌──────────────────────────────────────────────────────────────┐  │
│  │                    IAM Role                                  │  │
│  │  - Lambda Execution Role                                    │  │
│  │  - CloudWatch Logs Permissions                             │  │
│  └──────────────────────────────────────────────────────────────┘  │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
```

## Traffic Flow

### Normal Operation (Before Maintenance)
```
User Request → Existing ALB → Your App Target Group → Your Application
```

### Maintenance Mode (After Attaching Lambda TG)
```
User Request → Existing ALB → Lambda Target Group → Lambda Function → Maintenance Page
```

### Testing New ALB
```
User Request → New ALB → Lambda Target Group → Lambda Function → Maintenance Page
```

## Components Created by Terraform

1. **New Application Load Balancer**
   - Region: ap-southeast-7
   - Type: Application
   - Scheme: Internet-facing
   - Listener: HTTP:80 → Lambda Target Group

2. **Lambda Target Group**
   - Type: Lambda
   - Pre-attached to Lambda Function
   - Can be attached to multiple ALBs

3. **Lambda Function**
   - Runtime: Python 3.11
   - Handler: maintenance.lambda_handler
   - Returns: HTML maintenance page with HTTP 503
   - Environment: Configurable maintenance message

4. **Security Group**
   - Allows HTTP (80) and HTTPS (443) inbound
   - Allows all outbound traffic

5. **IAM Role**
   - Lambda execution role
   - CloudWatch Logs permissions

6. **CloudWatch Log Group**
   - Stores Lambda execution logs
   - Retention: 7 days

## Key Points

✅ **New ALB is separate** - Created for testing, not connected to your existing setup
✅ **Target Group is reusable** - Can be attached to your existing ALB manually
✅ **Lambda is pre-configured** - Already attached to the target group
✅ **No manual Lambda attachment needed** - Just attach the target group to your existing ALB
✅ **Easy toggle** - Switch between normal and maintenance mode by changing ALB listener rules

## Deployment Flow

```
1. Run Terraform
   ↓
2. Creates: New ALB + Target Group + Lambda
   ↓
3. Lambda auto-attached to Target Group
   ↓
4. New ALB auto-configured with Target Group
   ↓
5. You manually attach Target Group to Existing ALB
   ↓
6. Existing ALB now can route to Lambda for maintenance
```

## Usage Scenarios

### Scenario 1: Testing
- Use the **New ALB** to test the maintenance page
- Visit the ALB DNS name to see the maintenance page

### Scenario 2: Maintenance Mode
- Attach the **Lambda Target Group** to your **Existing ALB**
- Modify listener to forward all traffic to Lambda
- Users see maintenance page

### Scenario 3: Back to Normal
- Modify listener to forward back to your app target group
- Users see your application again

### Scenario 4: Scheduled Maintenance
- Create a listener rule with lower priority for Lambda
- Activate by changing rule priority
- Deactivate by lowering priority again
