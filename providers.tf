terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.27"
    }

    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 3.5.0"
    }

    helm = {
      source  = "hashicorp/helm"
      version = "~> 3.3.0"
    }

    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}
data "aws_eks_cluster_auth" "eks" {
  name = aws_eks_cluster.main.name
}

provider "kubernetes" {
  host = aws_eks_cluster.main.endpoint

  cluster_ca_certificate = base64decode(
    aws_eks_cluster.main.certificate_authority[0].data
  )

  token = data.aws_eks_cluster_auth.eks.token
}

provider "helm" {
  kubernetes = {
    config_path    = pathexpand("~/.kube/config")
    config_context = "arn:aws:eks:us-east-1:739786453678:cluster/aws-eks-cluster"
  }
}