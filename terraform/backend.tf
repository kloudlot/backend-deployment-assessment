terraform {
  backend "s3" {
    bucket       = "cloud-assessment-terraform-state-altschool"
    key          = "cloud-assessment/terraform.tfstate"
    region       = "eu-west-1"
    encrypt      = true
    use_lockfile = true
  }
}