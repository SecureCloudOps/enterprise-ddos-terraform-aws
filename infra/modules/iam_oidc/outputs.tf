output "role_arn" {
  value       = aws_iam_role.github_actions.arn
  description = "GitHub Actions IAM role ARN"
}
