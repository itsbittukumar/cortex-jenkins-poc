terraform {
  required_version = ">= 1.3.0"
}

# Local-only Terraform example. It does not create cloud resources.
variable "environment_name" {
  description = "Name used to label the local POC environment"
  type        = string
  default     = "cortex-jenkins-poc"
}

resource "terraform_data" "poc_marker" {
  input = {
    environment = var.environment_name
    purpose     = "authorized-security-scanning-poc"
  }
}

output "poc_environment" {
  value = terraform_data.poc_marker.output.environment
}
