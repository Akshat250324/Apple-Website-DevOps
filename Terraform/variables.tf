
variable "aws_region" {
  description = "AWS deployment region"
  type        = string
  default     = "ap-south-1"
}

variable "cluster_name" {
  description = "EKS cluster name"
  type        = string
  default     = "apple-website-eks"
}

variable "kubernetes_version" {
  description = "EKS Kubernetes version"
  type        = string
  default     = "1.34"
}

variable "instance_types" {
  description = "Worker node instance types"
  type        = list(string)
  default     = ["t3.medium"]
}

variable "node_count" {
  description = "Number of worker nodes"
  type        = number
  default     = 2
}

variable "admin_cidr" {
  description = "Your public IP in CIDR notation for EKS API access"
  type        = string
  default     = "0.0.0.0/0"
}
