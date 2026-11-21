output "ecr_repository_urls" {
  description = "Immutable-tag ECR repositories for the six application images."
  value       = { for name, repository in aws_ecr_repository.service : name => repository.repository_url }
}

output "github_image_publisher_role_arn" {
  description = "Role GitHub Actions can assume from the configured repository's main branch to push ECR images."
  value       = aws_iam_role.github_image_publisher.arn
}

output "monthly_budget_name" {
  description = "AWS Budgets alert name. Notifications are alerts only and do not stop resources."
  value       = aws_budgets_budget.nonprod_monthly.name
}

output "aws_account_id" {
  description = "AWS account that will own these resources when the configuration is applied."
  value       = data.aws_caller_identity.current.account_id
}
