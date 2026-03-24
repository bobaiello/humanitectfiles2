terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6"
    }
  }
}

provider "aws" {
  region = var.aws_region
  # Authentication config taken from local aws CLI
}

module "aws" {
  source = "./aws"
}

output "enabled_cloud_provider" {
  value = "aws"
}
output "k8s_cluster_name" {
  value = module.aws.k8s_cluster_name
}
output "k8s_connect_command" {
  value = "aws eks update-kubeconfig --region ${var.aws_region} --name ${module.aws.k8s_cluster_name}"
}
output "k8s_cluster_endpoint" {
  value = module.aws.k8s_cluster_endpoint
}
output "cluster_ca_certificate" {
  value     = module.aws.cluster_ca_certificate
  sensitive = true
}
output "agent_runner_irsa_role_arn" {
  value = module.aws.agent_runner_irsa_role_arn
}
output "gcp_agent_runner_service_account_email" {
  value = "(for GCP only)"
}
output "gcp_project_id" {
  value = "(for GCP only)"
}
output "gcp_region" {
  value = "(for GCP only)"
}
output "azure_agent_runner_managed_identity_client_id" {
  value = "(for Azure only)"
}
output "azure_tenant_id" {
  value = "(for Azure only)"
}
