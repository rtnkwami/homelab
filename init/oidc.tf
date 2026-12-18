locals {
  aws_oidc_audience = "sts.amazonaws.com"
}

resource "aws_iam_openid_connect_provider" "github" {
  url            = "https://token.actions.githubusercontent.com"
  client_id_list = [local.aws_oidc_audience]
}


# NOTE : This configuration for OIDC for Talos clusters can be found at:
# https://docs.siderolabs.com/talos/v1.13/security/iam-roles-for-service-accounts
# This OIDC configuration is used for AWS IRSA for the Talos cluster. The reason it's in the init project
# and not the talos project itself is to allow for cluster replacement without worrying about touching external state.

resource "tls_private_key" "talos_oidc_keys" {
  algorithm = "RSA"
}

resource "aws_secretsmanager_secret" "talos_oidc_pki" {
  name = "homelab/talos-oidc-pki"
  recovery_window_in_days = 0
}

resource "aws_secretsmanager_secret_version" "talos_oidc_pki" {
  secret_id = aws_secretsmanager_secret.talos_oidc_pki.id
  secret_string = jsonencode({
    public-key  = tls_private_key.talos_oidc_keys.public_key_pem
    private-key = tls_private_key.talos_oidc_keys.private_key_pem
  })
}

data "external" "pub_der" {
  program = ["bash", "-c", <<EOF
      set -euo pipefail
      pem=$(jq -r .pem)
      der=$(echo "$pem" | openssl pkey -pubin -inform PEM -outform DER | openssl dgst -sha256 -binary | base64 | tr -d '=' | tr '/+' '_-')
      jq -n --arg der "$der" '{"der":$der}'
    EOF
  ]
  query = { pem = tls_private_key.talos_oidc_keys.public_key_pem }
}

data "external" "modulus" {
  program = ["bash", "-c", <<EOF
      set -euo pipefail
      pem=$(jq -r .pem)
      modulus=$(echo "$pem" | openssl rsa -inform PEM -modulus -noout | cut -d'=' -f2 | xxd -r -p | base64 | tr -d '=' | tr '/+' '_-')
      jq -n --arg modulus "$modulus" '{"modulus":$modulus}'
    EOF
  ]
  query = { pem = tls_private_key.talos_oidc_keys.private_key_pem }
}

locals {
  talos_oidc_issuer_url               = "https://oidc.homelab.niovial.io"
  talos_oidc_openid_configuration_key = ".well-known/openid-configuration"
  talos_oidc_jwks_key                 = ".well-known/jwks"

  talos_oidc_openid_configuration = jsonencode({
    issuer                                = local.talos_oidc_issuer_url
    jwks_uri                              = "${local.talos_oidc_issuer_url}/${local.talos_oidc_jwks_key}"
    authorization_endpoint                = "urn:kubernetes:programmatic_authorization"
    response_types_supported              = ["id_token"]
    subject_types_supported               = ["public"]
    id_token_signing_alg_values_supported = ["RS256"]
    claims_supported                      = ["sub", "iss"]

  })

  talos_oidc_jwks = jsonencode({
    keys = [{
      use = "sig"
      alg = "RS256"
      kty = "RSA"
      kid = data.external.pub_der.result.der
      n   = data.external.modulus.result.modulus
      e   = "AQAB"
    }]
  })
}

resource "aws_iam_openid_connect_provider" "talos" {
  depends_on = [
    aws_s3_object.talos_openid_configuration,
    aws_s3_object.talos_jwks
  ]

  url            = local.talos_oidc_issuer_url
  client_id_list = [local.aws_oidc_audience]
}
