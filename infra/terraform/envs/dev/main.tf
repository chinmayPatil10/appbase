/**
 * Env: dev
 *
 * Composes the reusable modules into a single applyable stack:
 *   - GCP project + APIs + deployer SA
 *   - Artifact Registry for API images
 *   - Cloud Run service (placeholder image until APP-4 ships)
 *   - Firebase Hosting sites (admin + public)
 *   - GitHub OIDC for keyless CI deploys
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

provider "google" {
  region = var.region
}

provider "google-beta" {
  region = var.region
}

locals {
  environment = "dev"
}

module "project" {
  source = "../../modules/gcp-project"

  project_id      = var.project_id
  project_name    = "AppBase ${local.environment}"
  org_id          = var.org_id
  billing_account = var.billing_account
  environment     = local.environment
}

module "registry" {
  source = "../../modules/artifact-registry"

  project_id  = module.project.project_id
  region      = var.region
  environment = local.environment
}

module "api" {
  source = "../../modules/cloud-run-service"

  project_id   = module.project.project_id
  region       = var.region
  service_name = "appbase-api"
  environment  = local.environment

  env_vars = {
    APP_ENV = local.environment
  }
}

module "hosting" {
  source = "../../modules/firebase-hosting-sites"

  project_id  = module.project.project_id
  environment = local.environment
  site_suffix = var.site_suffix
  sites       = ["admin", "public"]
}

module "github_oidc" {
  source = "../../modules/github-oidc"

  project_id                     = module.project.project_id
  environment                    = local.environment
  github_owner                   = var.github_owner
  github_repo                    = var.github_repo
  deployer_service_account_email = module.project.deployer_service_account_email
  deployer_service_account_id    = module.project.deployer_service_account_id
}
