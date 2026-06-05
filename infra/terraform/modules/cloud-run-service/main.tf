/**
 * Module: cloud-run-service
 *
 * Provisions a Cloud Run service skeleton for the NestJS API. The image
 * defaults to a placeholder ("us-docker.pkg.dev/cloudrun/container/hello")
 * so the env can apply before APP-4 ships an image. CI replaces the image
 * tag on every deploy.
 *
 * Public ingress with allUsers invoker by default — APP-4 will wire auth at
 * the application layer (Supabase JWT verification + tenancy middleware).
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

resource "google_service_account" "runtime" {
  project      = var.project_id
  account_id   = "${var.service_name}-runtime"
  display_name = "${var.service_name} Cloud Run runtime identity (${var.environment})"
}

resource "google_cloud_run_v2_service" "this" {
  project  = var.project_id
  name     = var.service_name
  location = var.region
  ingress  = "INGRESS_TRAFFIC_ALL"

  labels = {
    environment = var.environment
    managed-by  = "terraform"
    app         = "appbase"
  }

  template {
    service_account = google_service_account.runtime.email

    scaling {
      min_instance_count = var.min_instances
      max_instance_count = var.max_instances
    }

    containers {
      image = var.image

      resources {
        limits = {
          cpu    = var.cpu
          memory = var.memory
        }
        cpu_idle = true
      }

      dynamic "env" {
        for_each = var.env_vars
        content {
          name  = env.key
          value = env.value
        }
      }

      ports {
        container_port = var.container_port
      }
    }
  }

  lifecycle {
    ignore_changes = [
      # CI deploys new image tags; terraform should not fight that.
      template[0].containers[0].image,
      client,
      client_version,
    ]
  }
}

resource "google_cloud_run_v2_service_iam_member" "public" {
  count = var.allow_unauthenticated ? 1 : 0

  project  = var.project_id
  location = google_cloud_run_v2_service.this.location
  name     = google_cloud_run_v2_service.this.name
  role     = "roles/run.invoker"
  member   = "allUsers"
}

output "service_url" {
  value = google_cloud_run_v2_service.this.uri
}

output "runtime_service_account_email" {
  value = google_service_account.runtime.email
}

output "service_name" {
  value = google_cloud_run_v2_service.this.name
}
