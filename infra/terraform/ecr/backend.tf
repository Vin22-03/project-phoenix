terraform {
  backend "s3" {
    bucket       = "phoenix-tfstate-576359434356"
    key          = "ecr/terraform.tfstate"
    region       = "ap-southeast-2"
    encrypt      = true
    use_lockfile = true
  }
}
