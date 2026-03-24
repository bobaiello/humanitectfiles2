
output "k8s_cluster_name" {
  value = google_container_cluster.get_started.name
}
output "k8s_cluster_endpoint" {
  value = "https://${google_container_cluster.get_started.endpoint}"
}
output "cluster_ca_certificate" {
  value     = google_container_cluster.get_started.master_auth[0].cluster_ca_certificate
  sensitive = true
}
output "gcp_agent_runner_service_account_email" {
  value = google_service_account.get_started_gke_service_account.email
}