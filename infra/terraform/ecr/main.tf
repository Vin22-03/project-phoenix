resource "aws_ecr_repository" "backend" {
  name                 = "phoenix/backend"
  image_tag_mutability = "IMMUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = {
    Project   = "Phoenix"
    ManagedBy = "Terraform"
  }
}

resource "aws_ecr_repository" "frontend" {
  name                 = "phoenix/frontend"
  image_tag_mutability = "IMMUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = {
    Project   = "Phoenix"
    ManagedBy = "Terraform"
  }
}
