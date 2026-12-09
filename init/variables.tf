variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "cloudflare_account_id" {
  sensitive = true
}

variable "homelab_oidc_access_key_id" {
  sensitive = true
}

variable "homelab_oidc_secret_access_key" {
  sensitive = true
}
