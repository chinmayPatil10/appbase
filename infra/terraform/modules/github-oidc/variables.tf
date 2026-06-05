variable "project_id" {
  type = string
}

variable "environment" {
  type = string
}

variable "github_owner" {
  type        = string
  description = "GitHub org/user that owns the repo."
}

variable "github_repo" {
  type        = string
  description = "GitHub repo name (without org prefix)."
}

variable "deployer_service_account_email" {
  type        = string
  description = "Service account that GitHub Actions impersonates."
}

variable "deployer_service_account_id" {
  type        = string
  description = "Fully-qualified resource ID of the deployer SA (projects/.../serviceAccounts/...)."
}
