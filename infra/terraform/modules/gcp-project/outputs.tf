output "project_id" {
  value       = google_project.this.project_id
  description = "Project ID created by this module."
}

output "project_number" {
  value       = google_project.this.number
  description = "Project number (used for some IAM bindings)."
}

output "deployer_service_account_email" {
  value       = google_service_account.deployer.email
  description = "Service account that CI uses for deploys."
}

output "deployer_service_account_id" {
  value       = google_service_account.deployer.id
  description = "Fully-qualified resource ID of the deployer SA."
}
