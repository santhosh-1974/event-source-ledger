variable "aws_region" {
  description = "AWS region for the non-production image registry and budget."
  type        = string
  default     = "us-east-1"
}

variable "environment_name" {
  description = "Short environment label applied to resource names and cost tags."
  type        = string
  default     = "dev"

  validation {
    condition     = can(regex("^[a-z0-9-]{2,12}$", var.environment_name))
    error_message = "environment_name must be 2-12 lowercase letters, digits, or hyphens."
  }
}

variable "github_repository" {
  description = "GitHub owner/repository allowed to publish images from main."
  type        = string
  default     = "santhosh-1974/event-source-ledger"

  validation {
    condition     = can(regex("^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$", var.github_repository))
    error_message = "github_repository must be in owner/repository format."
  }
}

variable "github_oidc_provider_arn" {
  description = "ARN of the account's existing token.actions.githubusercontent.com OIDC provider."
  type        = string

  validation {
    condition     = can(regex("^arn:[^:]+:iam::[0-9]{12}:oidc-provider/token\\.actions\\.githubusercontent\\.com$", var.github_oidc_provider_arn))
    error_message = "github_oidc_provider_arn must identify the GitHub Actions OIDC provider in this AWS account."
  }
}

variable "budget_alert_email" {
  description = "Email that receives AWS Budgets actual and forecast notifications."
  type        = string

  validation {
    condition     = can(regex("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$", var.budget_alert_email))
    error_message = "budget_alert_email must be a valid email address."
  }
}

variable "monthly_budget_usd" {
  description = "Monthly AWS Budgets alert threshold; this is not a spending cap."
  type        = number
  default     = 20

  validation {
    condition     = var.monthly_budget_usd > 0 && var.monthly_budget_usd <= 100
    error_message = "monthly_budget_usd must be greater than zero and no more than the authorized $100 credit balance."
  }
}
