variable "project_id" {
  type        = string
  description = "GCP project that Firebase is added to."
}

variable "environment" {
  type        = string
  description = "dev / prod."
}

variable "sites" {
  type        = list(string)
  description = "Logical site names — typically [\"admin\", \"public\"]."
  default     = ["admin", "public"]
}

variable "site_suffix" {
  type        = string
  description = "Random suffix to make site IDs unique across Firebase. Keep stable per env."
}
