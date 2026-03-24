
output "k8s_cluster_name" {
  value = aws_eks_cluster.get-started.name
}
output "k8s_cluster_endpoint" {
  value = aws_eks_cluster.get-started.endpoint
}
output "cluster_ca_certificate" {
  value     = aws_eks_cluster.get-started.certificate_authority[0].data
  sensitive = true
}
output "agent_runner_irsa_role_arn" {
  value = aws_iam_role.agent_runner_irsa_role.arn
}
