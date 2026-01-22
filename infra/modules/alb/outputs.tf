output "alb_arn" {
  value       = aws_lb.this.arn
  description = "ALB ARN"
}

output "alb_dns_name" {
  value       = aws_lb.this.dns_name
  description = "ALB DNS name"
}

output "alb_sg_id" {
  value       = aws_security_group.alb.id
  description = "ALB security group ID"
}

output "target_group_arn" {
  value       = aws_lb_target_group.this.arn
  description = "Target group ARN"
}

output "listener_arn" {
  value       = aws_lb_listener.http.arn
  description = "ALB listener ARN"
}
