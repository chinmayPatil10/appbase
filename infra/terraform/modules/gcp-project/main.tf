/**
 * Module: gcp-project
 *
 * Provisions a GCP project under the AppBase organization, links it to a
 * billing account, enables the APIs we need for Cloud Run / Artifact
 * Registry / Firebase Hosting / Secret Manager, and grants baseline IAM
 * to the deployer service account.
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

locals {
  required_apis = toset([
    "artifactregistry.googleapis.com",
    "cloudbuild.googleapis.com",
    "cloudresourcemanager.googleapis.com",
    "iam.googleapis.com",
    "iamcredentials.googleapis.com",
    "run.googleapis.com",
    "secretmanager.googleapis.com",
    "serviceusage.googleapis.com",
    "storage.googleapis.com",
    "firebase.googleapis.com",
    "firebasehosting.googleapis.com",
    "logging.googleapis.com",
    "monitoring.googleapis.com",
  ])
}

resource "google_project" "this" {
  name            = var.project_name
  project_id      = var.project_id
  org_id          = var.org_id
  billing_account = var.billing_account

  labels = merge(
    {
      environment = var.environment
      managed-by  = "terraform"
      app         = "appbase"
    },
    var.labels,
  )
}

resource "google_project_service" "this" {
  for_each = local.required_apis

  project = google_project.this.project_id
  service = each.value

  disable_on_destroy = false
}

resource "google_service_account" "deployer" {
  project      = google_project.this.project_id
  account_id   = "appbase-deployer"
  display_name = "AppBase CI/CD deployer (${var.environment})"
  description  = "Used by GitHub Actions for terraform apply + container deploys"

  depends_on = [google_project_service.this]
}

resource "google_project_iam_member" "deployer" {
  for_each = toset(var.deployer_roles)

  project = google_project.this.project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.deployer.email}"
}
