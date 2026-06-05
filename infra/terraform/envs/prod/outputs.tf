output "project_id" {
  value = module.project.project_id
}

output "deployer_service_account_email" {
  value = module.project.deployer_service_account_email
}

output "artifact_registry_url" {
  value = module.registry.repository_url
}

output "api_service_url" {
  value = module.api.service_url
}

output "api_runtime_service_account_email" {
  value = module.api.runtime_service_account_email
}

output "firebase_sites" {
  value = module.hosting.sites
}

output "firebase_default_urls" {
  value = module.hosting.default_urls
}

output "github_oidc_provider" {
  value = module.github_oidc.provider_name
}
