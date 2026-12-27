terraform {
    required_version = ">=1.5.0"
    required_providers {
      helm = {
        source = "hashicorp/helm"
        version = "~> 3.0"
      }
    }
}

provider "helm" {
    kubernetes = {
      config_path = pathexpand("~/.kube/k3s-local.yaml")
    }
}