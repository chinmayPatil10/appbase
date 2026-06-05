variable "project_id" {
  type        = string
  description = "GCP project ID for dev."
  default     = "appbase-dev"
}

variable "region" {
  type    = string
  default = "us-central1"
}

variable "org_id" {
  type        = string
  description = "GCP organization ID. Supplied via TF_VAR_org_id in CI."
}

variable "billing_account" {
  type        = string
  description = "GCP billing account ID. Supplied via TF_VAR_billing_account in CI."
}

variable "github_owner" {
  type        = string
  description = "GitHub org/user that owns the repo."
  default     = "appbase"
}

variable "github_repo" {
  type        = string
  description = "GitHub repo name."
  default     = "appbase"
}

variable "site_suffix" {
  type        = string
  description = "Stable random suffix appended to Firebase Hosting site IDs (e.g. \"a1b2\")."
}
