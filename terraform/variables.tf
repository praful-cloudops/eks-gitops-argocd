variable "region" {
  type    = string
  default = "us-east-1"
}

variable "cluster_name" {
  type    = string
  default = "demo-eks"
}

variable "cluster_version" {
  type    = string
  default = "1.31"
}

variable "vpc_cidr" {
  type    = string
  default = "10.50.0.0/16"
}

variable "node_instance_types" {
  type    = list(string)
  default = ["t3.large"]
}

variable "node_min_size" {
  type    = number
  default = 2
}

variable "node_max_size" {
  type    = number
  default = 5
}

variable "argocd_chart_version" {
  type    = string
  default = "7.7.5"
}

variable "lb_controller_chart_version" {
  type    = string
  default = "1.10.1"
}

locals {
  azs = ["${var.region}a", "${var.region}b", "${var.region}c"]

  tags = {
    Project   = "eks-gitops-argocd"
    ManagedBy = "terraform"
  }
}
