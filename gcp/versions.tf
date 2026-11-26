# Lab 9: the core of Spry (frontend, API, database) on Google Cloud.
#
# A separate root module with its own state: one plan here cannot touch the
# AWS configuration in infra/, and one there cannot touch this. Sign-in, the
# weekly report and the agenda parser stay on AWS (docs/adr/0008).
#
# Credentials: on a laptop, `gcloud auth application-default login`; in CI,
# Workload Identity Federation (iam.tf). No service account key exists.

terraform {
  required_version = ">= 1.10"

  cloud {
    organization = "ooad-dymp1"

    workspaces {
      name = "spry-gcp"
    }
  }

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 7.0"
    }
    google-beta = {
      source  = "hashicorp/google-beta"
      version = "~> 7.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.7"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region

  default_labels = {
    project_name = var.project_name
  }
}

# Firebase Hosting is only in the beta provider.
provider "google-beta" {
  project = var.project_id
  region  = var.region

  default_labels = {
    project_name = var.project_name
  }
}

data "google_project" "this" {}
