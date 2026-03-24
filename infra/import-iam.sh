terraform import module.aws.aws_iam_role.node eks-auto-node-example
terraform import module.aws.aws_iam_role.cluster eks-cluster-example
terraform import module.aws.aws_iam_role.agent_runner_irsa_role get-started-humanitec-kubernetes-agent-runner


# kubectl config view --raw -o jsonpath='{.clusters[0].cluster.certificate-authority-data}