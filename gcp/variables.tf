variable "project_id" {
  type        = string
  description = "The Google Cloud project ID: permanent, globally unique, 6-30 characters."

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.project_id))
    error_message = "6-30 lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "project_name" {
  type        = string
  default     = "spry"
  description = "Prefix of every name, and the project_name label."

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.project_name))
    error_message = "Lowercase letters, digits and dashes only."
  }
}

variable "region" {
  type        = string
  default     = "us-central1"
  description = "Tier 1 region: the lab's reference prices are for us-central1."
}

# --- database (database.tf) -------------------------------------------------

variable "db_tier" {
  type        = string
  default     = "db-f1-micro"
  description = "Smallest shared-core tier. It does not pause: stop it with activation_policy."
}

variable "db_activation_policy" {
  type        = string
  default     = "ALWAYS"
  description = "ALWAYS runs the instance, NEVER stops it (storage is still billed)."

  validation {
    condition     = contains(["ALWAYS", "NEVER"], var.db_activation_policy)
    error_message = "ALWAYS or NEVER."
  }
}

variable "db_disk_gb" {
  type    = number
  default = 10
}

# --- API (run.tf) -----------------------------------------------------------

variable "image_tag" {
  type        = string
  default     = "latest"
  description = "Tag of the backend image in Artifact Registry (CI pushes the commit SHA)."
}

variable "max_instances" {
  type        = number
  default     = 2
  description = "Caps the bill and the number of database connections."
}

# --- CI (iam.tf) ------------------------------------------------------------

variable "github_repository_id" {
  type        = string
  description = "Numeric ID of the GitHub repository (gh api repos/OWNER/REPO --jq .id). Names can be re-registered; IDs cannot."
}

variable "github_owner_id" {
  type        = string
  description = "Numeric ID of the repository owner (gh api users/OWNER --jq .id)."
}
