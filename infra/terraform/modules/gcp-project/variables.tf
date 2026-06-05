variable "project_id" {
  description = "Globally unique GCP project ID."
  type        = string
}

variable "project_name" {
  description = "Human-readable GCP project name."
  type        = string
}

variable "org_id" {
  description = "GCP organization ID."
  type        = string
}

variable "billing_account" {
  description = "GCP billing account to link."
  type        = string
}

variable "environment" {
  description = "Logical environment name (dev, prod)."
  type        = string
}

variable "labels" {
  description = "Additional labels to merge onto the project."
  type        = map(string)
  default     = {}
}

variable "deployer_roles" {
  description = "IAM roles granted to the appbase-deployer service account."
  type        = list(string)
  default = [
    "roles/run.admin",
    "roles/artifactregistry.admin",
    "roles/iam.serviceAccountUser",
    "roles/storage.admin",
    "roles/firebasehosting.admin",
    "roles/secretmanager.admin",
    "roles/logging.viewer",
  ]
}
