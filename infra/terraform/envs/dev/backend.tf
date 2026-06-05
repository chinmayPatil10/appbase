terraform {
  # Bucket name comes from the bootstrap stack output `state_bucket`.
  # Set it via `terraform init -backend-config=...` or edit here once known.
  backend "gcs" {
    bucket = "appbase-tf-state-state"
    prefix = "envs/dev"
  }
}
