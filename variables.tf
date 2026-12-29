variable "env" {
  description = "Deployment environment"
  type        = string
  default     = "dev"
}


variable "availability_zones" {
  type    = list(string)
  default = ["us-east-1a", "us-east-1b", "us-east-1c"]
}

variable "public_subnet_cidrs" {
  type = list(string)
  default = [
    "10.99.1.0/24",
    "10.99.2.0/24",
    "10.99.3.0/24"
  ]
}

variable "private_subnet_cidrs" {
  type = list(string)
  default = [
    "10.99.10.0/24",
    "10.99.20.0/24",
    "10.99.30.0/24"
  ]
}

#####
# RDS
#####

variable "engine" {
  description = "Aurora database engine"
  type        = string
  default     = "aurora-postgresql"
}

variable "db_username" {
  description = "Aurora master username"
  type        = string
  default     = "dbadmin"
}

variable "db_password" {
  description = "Aurora master password"
  type        = string
  sensitive   = true
}

#####
# EKS
#####
variable "eks_cluster_name" {
  description = "Name of the EKS cluster"
  type        = string
  default     = "aws-eks-cluster"
}

#####################
# Certificate Manager
######################

variable "domain_name" {
  description = "Domain name for the ALB certificate"
  type        = string
  default     = "app.example.com"
}

variable "hosted_zone_name" {
  description = "Route 53 public hosted zone"
  type        = string
  default     = "example.com"
}