/**
 * Bootstrap: provisions the GCS bucket that holds remote Terraform state
 * for every environment. Run this ONCE per organization with local state,
 * then commit nothing else from here — env stacks reference the bucket via
 * their backend config.
 *
 * Usage:
 *   cd infra/terraform/bootstrap
 *   terraform init
 *   terraform apply -var="project_id=appbase-tf-state" -var="org_id=YOUR_ORG_ID" -var="billing_account=YOUR_BILLING_ACCOUNT"
 *
 * After this completes, each env's `backend.tf` should point at the bucket
 * with a distinct prefix.
 */

terraform {
  required_version = ">= 1.6.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

provider "google" {
  region = var.region
}

resource "google_project" "tf_state" {
  name            = "AppBase TF State"
  project_id      = var.project_id
  org_id          = var.org_id
  billing_account = var.billing_account
}

resource "google_project_service" "storage" {
  project = google_project.tf_state.project_id
  service = "storage.googleapis.com"

  disable_on_destroy = false
}

resource "google_storage_bucket" "tf_state" {
  name                        = "${var.project_id}-state"
  project                     = google_project.tf_state.project_id
  location                    = var.region
  force_destroy               = false
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"

  versioning {
    enabled = true
  }

  lifecycle {
    prevent_destroy = true
  }

  depends_on = [google_project_service.storage]
}

output "state_bucket" {
  description = "Name of the GCS bucket that holds remote terraform state. Use in env backend configs."
  value       = google_storage_bucket.tf_state.name
}

output "state_project_id" {
  description = "GCP project that owns the state bucket."
  value       = google_project.tf_state.project_id
}
