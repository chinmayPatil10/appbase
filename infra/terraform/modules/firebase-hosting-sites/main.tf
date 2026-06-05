/**
 * Module: firebase-hosting-sites
 *
 * Adds Firebase to an existing GCP project, then creates one Hosting site
 * per logical front-end (admin + public). Site IDs must be globally unique
 * across Firebase — use `<env>-<name>-<random suffix>` pattern via input.
 */

terraform {
  required_version = ">= 1.6.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
    google-beta = {
      source  = "hashicorp/google-beta"
      version = "~> 5.0"
    }
  }
}

resource "google_firebase_project" "this" {
  provider = google-beta
  project  = var.project_id
}

resource "google_firebase_hosting_site" "site" {
  provider = google-beta
  for_each = toset(var.sites)

  project = var.project_id
  site_id = "${each.value}-${var.environment}-${var.site_suffix}"

  depends_on = [google_firebase_project.this]
}

output "sites" {
  description = "Map of logical name -> Firebase Hosting site id."
  value = {
    for name, s in google_firebase_hosting_site.site : name => s.site_id
  }
}

output "default_urls" {
  description = "Map of logical name -> default *.web.app URL."
  value = {
    for name, s in google_firebase_hosting_site.site : name => s.default_url
  }
}
