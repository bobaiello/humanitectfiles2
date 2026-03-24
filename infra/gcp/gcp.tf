terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 7"
    }
  }
}

locals {
  gcp_cluster_name = "get-started-gke"
}

# GKE autopilot cluster
resource "google_container_cluster" "get_started" {
  name                = local.gcp_cluster_name
  description         = "Temporary cluster for the Humanitec Platform Orchestrator Get started tutorial"
  location            = var.gcp_region
  enable_autopilot    = true
  deletion_protection = false
  workload_identity_config {
    workload_pool = "${var.gcp_project_id}.svc.id.goog"
  }
}

# Workload identity on GKE
# Google IAM service account for the runner
resource "google_service_account" "get_started_gke_service_account" {
  account_id   = "get-started-gke-runner"
  display_name = "GKE Service Account for the Get started tutorial"
}

# Grant IAM service account the role that it needs
resource "google_project_iam_member" "get_started_cloudsql_admin" {
  project = var.gcp_project_id
  role    = "roles/cloudsql.admin"
  member  = "serviceAccount:${google_service_account.get_started_gke_service_account.email}"
}
# Create an IAM allow policy that gives the Kubernetes ServiceAccount access to impersonate the IAM service account
resource "google_service_account_iam_member" "admin-account-iam" {
  service_account_id = google_service_account.get_started_gke_service_account.id
  role               = "roles/iam.workloadIdentityUser"
  member             = "serviceAccount:${var.gcp_project_id}.svc.id.goog[humanitec-kubernetes-agent-runner-job-ns/humanitec-kubernetes-agent-runner-job]"
}
