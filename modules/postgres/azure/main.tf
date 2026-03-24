# Module for creating a simple default Azure Database for PostgreSQL Flexible Server
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

locals {
  db_name     = "get_started"
  db_username = "get_started"
}

data "azurerm_resource_group" "get_started" {
  name = "get-started-rg"
}

resource "random_string" "db_password" {
  length  = 12
  lower   = true
  upper   = true
  numeric = true
  special = false
}

# Minimalistic Postgres Flexible Server instance accessible from anywhere
resource "azurerm_postgresql_flexible_server" "get_started" {
  name                   = "get-started-postgres"
  resource_group_name    = data.azurerm_resource_group.get_started.name
  location               = data.azurerm_resource_group.get_started.location
  version                = "16"
  administrator_login    = local.db_username
  administrator_password = random_string.db_password.result
  storage_mb             = 32768
  sku_name               = "B_Standard_B1ms"
  backup_retention_days  = 7
}

# Firewall rule to allow access from anywhere
resource "azurerm_postgresql_flexible_server_firewall_rule" "allow_all" {
  name             = "allow-all"
  server_id        = azurerm_postgresql_flexible_server.get_started.id
  start_ip_address = "0.0.0.0"
  end_ip_address   = "255.255.255.255"
}

# Database in the Flexible Server instance
resource "azurerm_postgresql_flexible_server_database" "get_started" {
  name      = local.db_name
  server_id = azurerm_postgresql_flexible_server.get_started.id
  collation = "en_US.utf8"
  charset   = "UTF8"
}
