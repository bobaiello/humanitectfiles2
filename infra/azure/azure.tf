terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4"
    }
  }
}

locals {
  aks_cluster_name = "get-started-aks"
}

data "azurerm_client_config" "current" {}

resource "azurerm_resource_group" "get_started" {
  name     = "get-started-rg"
  location = var.azure_location
}

# AKS cluster - Free tier, simplest possible
resource "azurerm_kubernetes_cluster" "get_started" {
  name                = local.aks_cluster_name
  location            = azurerm_resource_group.get_started.location
  resource_group_name = azurerm_resource_group.get_started.name
  dns_prefix          = "get-started"

  sku_tier = "Free"

  default_node_pool {
    name       = "system"
    node_count = 1
    vm_size    = "Standard_D2s_v6"

    upgrade_settings {
      max_surge = "10%"
    }
  }

  identity {
    type = "SystemAssigned"
  }

  # Required for Workload Identity
  oidc_issuer_enabled       = true
  workload_identity_enabled = true

  azure_active_directory_role_based_access_control {
    azure_rbac_enabled = true
    tenant_id          = data.azurerm_client_config.current.tenant_id
  }
}

# User Assigned Managed Identity for the Humanitec runner
resource "azurerm_user_assigned_identity" "runner" {
  name                = "get-started-runner"
  location            = azurerm_resource_group.get_started.location
  resource_group_name = azurerm_resource_group.get_started.name
}

# Allow the runner managed identity to manage resources in the resource group
# (needed to provision Azure Database for PostgreSQL Flexible Server at runtime)
resource "azurerm_role_assignment" "runner_contributor" {
  scope                = azurerm_resource_group.get_started.id
  role_definition_name = "Contributor"
  principal_id         = azurerm_user_assigned_identity.runner.principal_id
}

# Grant the current Azure CLI user cluster admin access
resource "azurerm_role_assignment" "aks_cluster_admin" {
  scope                = azurerm_kubernetes_cluster.get_started.id
  role_definition_name = "Azure Kubernetes Service RBAC Cluster Admin"
  principal_id         = data.azurerm_client_config.current.object_id
}

# Federated Identity Credential - links the Kubernetes ServiceAccount to the managed identity
resource "azurerm_federated_identity_credential" "runner" {
  name      = "get-started-runner"
  audience  = ["api://AzureADTokenExchange"]
  issuer    = azurerm_kubernetes_cluster.get_started.oidc_issuer_url
  subject   = "system:serviceaccount:humanitec-kubernetes-agent-runner-job-ns:humanitec-kubernetes-agent-runner-job"
  parent_id = azurerm_user_assigned_identity.runner.id
}
