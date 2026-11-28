terraform {
  backend "s3" {
    key          = "day13/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
