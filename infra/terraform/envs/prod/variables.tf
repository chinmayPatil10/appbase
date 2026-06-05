variable "project_id" {
  type    = string
  default = "appbase-prod"
}

variable "region" {
  type    = string
  default = "us-central1"
}

variable "org_id" {
  type = string
}

variable "billing_account" {
  type = string
}

variable "github_owner" {
  type    = string
  default = "appbase"
}

variable "github_repo" {
  type    = string
  default = "appbase"
}

variable "site_suffix" {
  type        = string
  description = "Stable random suffix for Firebase Hosting site IDs."
}
