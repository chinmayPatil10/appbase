variable "project_id" {
  description = "GCP project ID that will hold the Terraform state bucket. Must be globally unique."
  type        = string
}

variable "org_id" {
  description = "GCP organization ID under which the state project lives."
  type        = string
}

variable "billing_account" {
  description = "GCP billing account ID linked to the state project."
  type        = string
}

variable "region" {
  description = "GCP region for the state bucket."
  type        = string
  default     = "us-central1"
}
