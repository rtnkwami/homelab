data "aws_caller_identity" "current" {}

data "aws_iam_policy" "homelab_permissions_boundary" {
  name = "homelab-permissions-boundary"
}

module "external-secrets-operator" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-role"
  version = "6.11.3"

  name = "external-secrets-operator"
  path = "/homelab/"

  description = "Role used to access homelab secrets"

  use_name_prefix = false

  enable_oidc        = true
  oidc_provider_urls = [var.oidc_issuer]
  oidc_subjects      = ["system:serviceaccount:external-secrets:external-secrets"]
  oidc_audiences     = ["sts.amazonaws.com"]

  policies = {
    homelab-secrets-access = aws_iam_policy.homelab_secrets_access.arn
  }
  permissions_boundary = data.aws_iam_policy.homelab_permissions_boundary.arn
}


resource "aws_iam_policy" "homelab_secrets_access" {
  name = "homelab-secrets-access"
  path = "/homelab/"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "secretsmanager:ListSecrets",
          "secretsmanager:BatchGetSecretValue"
        ],
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "secretsmanager:GetResourcePolicy",
          "secretsmanager:GetSecretValue",
          "secretsmanager:DescribeSecret",
          "secretsmanager:ListSecretVersionIds"
        ],
        Resource : "arn:aws:secretsmanager:${var.aws_region}:${data.aws_caller_identity.current.account_id}:secret:homelab/*"
      }
    ]
  })
}
