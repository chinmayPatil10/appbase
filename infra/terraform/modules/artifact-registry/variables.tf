variable "project_id" {
  type        = string
  description = "GCP project where the registry lives."
}

variable "region" {
  type        = string
  description = "GCP region for the registry."
}

variable "repository_id" {
  type        = string
  description = "Repository name (lower-case, hyphens)."
  default     = "appbase"
}

variable "environment" {
  type        = string
  description = "Logical environment label (dev, prod)."
}
