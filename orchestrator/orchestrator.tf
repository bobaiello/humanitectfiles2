data "local_file" "agent_runner_public_key" {
  filename = "./runner_public_key.pem"
}
data "local_file" "agent_runner_private_key" {
  filename = "./runner_private_key.pem"
}

# cluster_ca_certificate = base64decode(var.cluster_ca_certificate)
# Configure the Kubernetes provider for accessing the demo cluster
provider "kubernetes" {
  host                   = var.k8s_cluster_endpoint
  cluster_ca_certificate = base64decode(data.aws_eks_cluster.cluster.certificate_authority[0].data)
  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    args        = var.enabled_cloud_provider == "aws" ? ["eks", "get-token", "--output", "json", "--cluster-name", var.k8s_cluster_name, "--region", var.aws_region] : var.enabled_cloud_provider == "azure" ? ["get-token", "--login", "azurecli", "--server-id", "6dae42f8-4368-4678-94ff-3960e28e3630"] : null
    command     = var.enabled_cloud_provider == "aws" ? "aws" : var.enabled_cloud_provider == "azure" ? "kubelogin" : "gke-gcloud-auth-plugin"
  }
}

# Configure the Helm provider to use the cloud CLI for K8s auth
provider "helm" {
  kubernetes = {
    host                   = var.k8s_cluster_endpoint
    cluster_ca_certificate = base64decode(var.cluster_ca_certificate)
    exec = {
      api_version = "client.authentication.k8s.io/v1beta1"
      args        = var.enabled_cloud_provider == "aws" ? ["eks", "get-token", "--output", "json", "--cluster-name", var.k8s_cluster_name, "--region", var.aws_region] : var.enabled_cloud_provider == "azure" ? ["get-token", "--login", "azurecli", "--server-id", "6dae42f8-4368-4678-94ff-3960e28e3630"] : null
      command     = var.enabled_cloud_provider == "aws" ? "aws" : var.enabled_cloud_provider == "azure" ? "kubelogin" : "gke-gcloud-auth-plugin"
    }
  }
}

# Install the Kubernetes agent runner Helm chart and its prerequisites and register the runner with the Orchestrator
module "kubernetes_agent_runner" {
  source = "github.com/humanitec-tf-modules/kubernetes-agent-orchestrator-runner"

  humanitec_org_id = var.orchestrator_org
  private_key_path = "./runner_private_key.pem"
  public_key_path  = "./runner_public_key.pem"

  # Workload Identity configuration - link to the cloud IAM identity created above
  service_account_annotations = var.enabled_cloud_provider == "aws" ? {
    "eks.amazonaws.com/role-arn" = var.agent_runner_irsa_role_arn
    } : var.enabled_cloud_provider == "azure" ? {
    "azure.workload.identity/client-id" = var.azure_agent_runner_managed_identity_client_id
    } : {
    "iam.gke.io/gcp-service-account" = var.gcp_agent_runner_service_account_email
  }

  pod_template = var.enabled_cloud_provider == "azure" ? jsonencode({
    metadata = {
      labels = {
        "azure.workload.identity/use" = "true"
      }
    }
  }) : null
}

# Assign a pre-existing ClusterRole to the service account used by the runner
# to enable the runner to create deployments in other namespaces
resource "kubernetes_cluster_role_binding" "runner_inner_cluster_admin" {
  metadata {
    name = "humanitec-kubernetes-agent-runner-cluster-admin"
  }
  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = "admin"
  }
  subject {
    kind      = "ServiceAccount"
    name      = module.kubernetes_agent_runner.k8s_job_service_account_name
    namespace = module.kubernetes_agent_runner.k8s_job_namespace
  }
}
