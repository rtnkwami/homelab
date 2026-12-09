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

module "iam_role_creator" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-role"
  version = "6.11.3"

  name            = "iam-role-creator"
  path            = "/homelab/"
  use_name_prefix = false

  enable_oidc        = true
  oidc_provider_urls = [aws_iam_openid_connect_provider.talos.url]
  oidc_audiences     = ["sts.amazonaws.com"]
  oidc_subjects      = ["system:serviceaccount:flux-system:iam-role-creator"]

  policies = {
    iam-role-creator = aws_iam_policy.iam_role_creator.arn
  }
  permissions_boundary = aws_iam_policy.role_creator_boundary.arn
}
