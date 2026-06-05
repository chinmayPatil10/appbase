terraform {
  backend "gcs" {
    bucket = "appbase-tf-state-state"
    prefix = "envs/prod"
  }
}
