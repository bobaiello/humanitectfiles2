
output "k8s_cluster_name" {
  value = azurerm_kubernetes_cluster.get_started.name
}
output "k8s_cluster_endpoint" {
  value = nonsensitive(azurerm_kubernetes_cluster.get_started.kube_config[0].host)
}
output "cluster_ca_certificate" {
  value     = azurerm_kubernetes_cluster.get_started.kube_config[0].cluster_ca_certificate
  sensitive = true
}
output "resource_group_name" {
  value = azurerm_resource_group.get_started.name
}
output "azure_agent_runner_managed_identity_client_id" {
  value = azurerm_user_assigned_identity.runner.client_id
}
output "azure_tenant_id" {
  value = data.azurerm_client_config.current.tenant_id
}
