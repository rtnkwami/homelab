module "talos_ci_runner" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-role"
  version = "6.11.3"

  name            = "talos-ci-runner"
  path            = "/homelab/"
  use_name_prefix = false

  enable_github_oidc     = true
  oidc_wildcard_subjects = ["repo:rtnkwami@177411075/homelab@1352455190:*"]

  policies = {
    iam-role-creator = aws_iam_policy.iam_role_creator.arn
  }
  permissions_boundary = aws_iam_policy.talos_ci_permissions_boundary.arn
}


