variable "project_id" {
  type = string
}

variable "region" {
  type = string
}

variable "service_name" {
  type        = string
  description = "Cloud Run service name (e.g. appbase-api)."
}

variable "environment" {
  type = string
}

variable "image" {
  type        = string
  description = "Container image to deploy. CI overwrites this on every push."
  default     = "us-docker.pkg.dev/cloudrun/container/hello"
}

variable "container_port" {
  type    = number
  default = 8080
}

variable "min_instances" {
  type    = number
  default = 0
}

variable "max_instances" {
  type    = number
  default = 10
}

variable "cpu" {
  type    = string
  default = "1"
}

variable "memory" {
  type    = string
  default = "512Mi"
}

variable "env_vars" {
  type        = map(string)
  default     = {}
  description = "Non-secret env vars. Secrets get mounted via Secret Manager — see APP-4."
}

variable "allow_unauthenticated" {
  type        = bool
  default     = true
  description = "Set false to disable public invoker (e.g. internal-only services)."
}
