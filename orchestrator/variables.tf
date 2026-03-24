variable "orchestrator_org" {
  description = "Humanitec organization ID"
  type        = string
}

variable "k8s_cluster_name" {
  description = "Name of the Kubernetes cluster"
  type        = string
}

variable "k8s_cluster_endpoint" {
  description = "Kubernetes cluster API endpoint URL"
  type        = string
}

variable "cluster_ca_certificate" {
  description = "Base64-encoded cluster CA certificate"
  type        = string
}

variable "enabled_cloud_provider" {
  description = "Cloud provider to use: aws, azure, or gcp"
  type        = string
  validation {
    condition     = contains(["aws", "azure", "gcp"], var.enabled_cloud_provider)
    error_message = "Must be one of: aws, azure, gcp."
  }
}

variable "aws_region" {
  description = "AWS region (required when enabled_cloud_provider is aws)"
  type        = string
  default     = null
}

variable "agent_runner_irsa_role_arn" {
  description = "IAM Role ARN for IRSA (required when enabled_cloud_provider is aws)"
  type        = string
  default     = null
}

variable "azure_agent_runner_managed_identity_client_id" {
  description = "Azure managed identity client ID for the agent runner (required when enabled_cloud_provider is azure)"
  type        = string
  default     = null
}

variable "gcp_agent_runner_service_account_email" {
  description = "GCP service account email for Workload Identity (required when enabled_cloud_provider is gcp)"
  type        = string
  default     = null
}