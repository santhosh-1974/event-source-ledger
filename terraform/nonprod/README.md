# Non-production AWS foundation

This root module is a preparation-only first slice for Phase 11. It creates
the six immutable-tag ECR repositories, push-on-upload vulnerability scanning,
a GitHub Actions OIDC role restricted to this repository's `main` branch, and
a monthly AWS Budgets alert for the entire AWS account. It does **not** create
or deploy ECS, a load balancer, networking, RDS, SQS, SES, or application tasks.

No AWS resources have been provisioned. Do not run `terraform apply` until the
cost estimate, AWS account, budget recipient, and deployment design have been
reviewed and explicitly approved. AWS Budgets notifications are delayed alerts,
not an enforceable spending cap; costs can exceed the remaining $100 credit.
The default $20 budget is a monthly alert threshold, not a credit limit.

## Prerequisites

- Terraform 1.5 or later.
- AWS CLI credentials for the intended non-production account (not required
  for `fmt`, `init`, or `validate`).
- An existing account-level GitHub Actions OIDC provider. This module does not
  create or modify the account-wide provider.
- An email address able to receive AWS Budgets notifications.

Copy `terraform.tfvars.example` to `terraform.tfvars` and replace the example
OIDC provider ARN and alert email. Do not place AWS credentials, application
secrets, or database passwords in Terraform variables or state.

## Local checks only

```powershell
terraform fmt -check
terraform init -backend=false
terraform validate
```

An eventual plan requires approved AWS credentials and the local tfvars file:

```powershell
terraform plan -var-file=terraform.tfvars -out=nonprod.tfplan
```

Review the account ID and every planned resource before any apply. The image
publisher role permits pushing but not deleting repositories or images.
Repositories reject tag overwrites and retain the ten most recent images;
publishing uses service-plus-commit-SHA tags. The existing GHCR publication
workflow is unchanged by this preparation slice.

## Remaining Phase 11 work

- Review a cost estimate against the available $100 AWS credits; choose an
  environment lifetime and shutdown procedure.
- Define the ECS/RDS network and task architecture, HTTPS certificate/domain,
  database secret lifecycle, migrations, SQS/SES settings, backups, logs, and
  alarms.
- After approval, create/verify the OIDC provider, inspect the Terraform plan,
  provision the approved foundation, then deploy and smoke-test a non-production
  application environment. Tear down only resources explicitly designated as
  temporary, while preserving any required database backup.
