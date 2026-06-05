/**
 * Module: artifact-registry
 *
 * One Docker repository per env that the NestJS API images get pushed to.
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

resource "google_artifact_registry_repository" "containers" {
  project       = var.project_id
  location      = var.region
  repository_id = var.repository_id
  description   = "AppBase container images (${var.environment})"
  format        = "DOCKER"

  labels = {
    environment = var.environment
    managed-by  = "terraform"
    app         = "appbase"
  }
}

output "repository_id" {
  value = google_artifact_registry_repository.containers.repository_id
}

output "repository_url" {
  description = "Docker registry hostname/path (e.g. us-central1-docker.pkg.dev/<project>/<repo>)."
  value       = "${var.region}-docker.pkg.dev/${var.project_id}/${google_artifact_registry_repository.containers.repository_id}"
}
