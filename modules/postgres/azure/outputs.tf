output "identifier" {
  value = azurerm_postgresql_flexible_server.get_started.id
}
output "host" {
  value = azurerm_postgresql_flexible_server.get_started.fqdn
}
output "port" {
  value = 5432
}
output "database" {
  value = local.db_name
}
output "username" {
  value = local.db_username
}
output "password" {
  value     = random_string.db_password.result
  sensitive = true
}
output "humanitec_metadata" {
  description = "Metadata for the Orchestrator"
  value = merge(
    {
      "Identifier" = azurerm_postgresql_flexible_server.get_started.id
    },
    {
      "Host" = azurerm_postgresql_flexible_server.get_started.fqdn
    },
    {
      "Port" = 5432
    },
    {
      "Database" = local.db_name
    },
    {
      "Azure portal URL" = "https://portal.azure.com/#resource${azurerm_postgresql_flexible_server.get_started.id}/overview"
    }
  )
}
