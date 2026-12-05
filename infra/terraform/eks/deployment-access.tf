resource "aws_iam_role" "jenkins_deploy" {
  name = "phoenix-eks-deploy"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        AWS = "arn:aws:iam::576359434356:user/phoenix-jenkins"
      }
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "jenkins_deploy" {
  name = "PhoenixEksDeploymentPolicy"
  role = aws_iam_role.jenkins_deploy.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "eks:DescribeCluster"
      Resource = module.eks.cluster_arn
    }]
  })
}

resource "aws_eks_access_entry" "jenkins_deploy" {
  cluster_name      = module.eks.cluster_name
  principal_arn     = aws_iam_role.jenkins_deploy.arn
  kubernetes_groups = ["phoenix-deployers"]
  type              = "STANDARD"
}
