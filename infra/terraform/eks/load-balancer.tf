locals {
  alb_oidc_provider = split("oidc-provider/", module.eks.oidc_provider_arn)[1]
}

resource "aws_iam_policy" "alb_controller" {
  name   = "PhoenixALBControllerPolicy"
  policy = file("${path.module}/alb-iam-policy.json")
}

resource "aws_iam_role" "alb_controller" {
  name = "phoenix-eks-alb-controller"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Federated = module.eks.oidc_provider_arn
      }
      Action = "sts:AssumeRoleWithWebIdentity"
      Condition = {
        StringEquals = {
          "${local.alb_oidc_provider}:aud" = "sts.amazonaws.com"
          "${local.alb_oidc_provider}:sub" = "system:serviceaccount:kube-system:aws-load-balancer-controller"
        }
      }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "alb_controller" {
  role       = aws_iam_role.alb_controller.name
  policy_arn = aws_iam_policy.alb_controller.arn
}
