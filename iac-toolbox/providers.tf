terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "3.3.0"
    }
    vsphere = {
      source  = "vmware/vsphere"
      version = "2.18.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "2.9.1"
    }
    random = {
      source  = "hashicorp/random"
      version = "3.9.1"
    }
  }
}
