terraform {
  required_version = ">= 1.12.0, < 2.0.0"

  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5.3"
    }
  }
}

resource "local_file" "project" {
  filename = "${path.module}/generated/project.txt"
  content  = "service=${var.service_name}\n"
}
