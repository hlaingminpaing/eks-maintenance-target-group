output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = aws_lb.maintenance_alb.dns_name
}

output "alb_arn" {
  description = "ARN of the Application Load Balancer"
  value       = aws_lb.maintenance_alb.arn
}

output "target_group_arn" {
  description = "ARN of the Lambda Target Group (use this to attach to existing ALB)"
  value       = aws_lb_target_group.lambda_tg.arn
}

output "lambda_function_name" {
  description = "Name of the Lambda function"
  value       = aws_lambda_function.maintenance_lambda.function_name
}

output "lambda_function_arn" {
  description = "ARN of the Lambda function"
  value       = aws_lambda_function.maintenance_lambda.arn
}

output "security_group_id" {
  description = "ID of the ALB security group"
  value       = aws_security_group.alb_sg.id
}
