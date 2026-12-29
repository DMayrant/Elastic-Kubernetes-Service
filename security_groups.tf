############################################
# ALB Security Group
############################################

resource "aws_security_group" "alb_sg" {
  name        = "alb-sg-${var.env}"
  description = "TLS Termination HTTPS to HTTP Security Group"
  vpc_id      = aws_vpc.main_vpc.id

  ingress {
    description = "HTTP from internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS from internet"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description     = "HTTP to EKS worker nodes"
    from_port       = 30080
    to_port         = 30080
    protocol        = "tcp"
    security_groups = [aws_security_group.eks_node_sg.id]
  }

  tags = {
    Name        = "ALB-SG"
    Environment = var.env
  }
}

resource "aws_vpc_security_group_ingress_rule" "alb_to_eks" {
  security_group_id            = aws_security_group.eks_node_sg.id
  referenced_security_group_id = aws_security_group.alb_sg.id

  from_port   = 30080
  to_port     = 30080
  ip_protocol = "tcp"
}

############################################
# SSM VPC Endpoints Security Group
############################################

resource "aws_security_group" "endpoints_sg" {
  name        = "ssm-endpoints-sg-${var.env}"
  description = "HTTPS access to SSM interface endpoints"
  vpc_id      = aws_vpc.main_vpc.id

  ingress {
    description     = "HTTPS from EKS worker nodes"
    from_port       = 443
    to_port         = 443
    protocol        = "tcp"
    security_groups = [aws_security_group.eks_node_sg.id]
  }

  tags = {
    Name        = "SSM-Endpoints-SG"
    Environment = var.env
  }
}

############################################
# EKS Control Plane Security Group
############################################

resource "aws_security_group" "eks_cluster_sg" {
  name        = "eks-cluster-sg-${var.env}"
  description = "EKS control plane security group"
  vpc_id      = aws_vpc.main_vpc.id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "EKS-Cluster-SG"
    Environment = var.env
  }
}

############################################
# EKS Worker Node Security Group
############################################

resource "aws_security_group" "eks_node_sg" {
  name        = "eks-node-sg-${var.env}"
  description = "EKS worker node security group"
  vpc_id      = aws_vpc.main_vpc.id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "EKS-Node-SG"
    Environment = var.env
  }
}

############################################
# Worker Nodes to Kubernetes API Server
############################################

resource "aws_vpc_security_group_ingress_rule" "eks_api" {
  security_group_id            = aws_security_group.eks_cluster_sg.id
  referenced_security_group_id = aws_security_group.eks_node_sg.id

  from_port   = 443
  to_port     = 443
  ip_protocol = "tcp"
}

############################################
# Control Plane to Kubelet
############################################

resource "aws_vpc_security_group_ingress_rule" "kubelet" {
  security_group_id            = aws_security_group.eks_node_sg.id
  referenced_security_group_id = aws_security_group.eks_cluster_sg.id

  from_port   = 10250
  to_port     = 10250
  ip_protocol = "tcp"
}

############################################
# Control Plane to HTTPS Webhooks
############################################

resource "aws_vpc_security_group_ingress_rule" "webhooks" {
  security_group_id            = aws_security_group.eks_node_sg.id
  referenced_security_group_id = aws_security_group.eks_cluster_sg.id

  from_port   = 443
  to_port     = 443
  ip_protocol = "tcp"
}

############################################
# Inter-Node Communication
############################################

resource "aws_vpc_security_group_ingress_rule" "node_communication" {
  security_group_id            = aws_security_group.eks_node_sg.id
  referenced_security_group_id = aws_security_group.eks_node_sg.id

  ip_protocol = "-1"
}

############################################
# Aurora PostgreSQL Security Group
############################################

resource "aws_security_group" "aurora_sg" {
  name        = "aurora-sg-${var.env}"
  description = "Aurora PostgreSQL security group"
  vpc_id      = aws_vpc.main_vpc.id

  tags = {
    Name        = "Aurora-SG"
    Environment = var.env
  }
}

############################################
# EKS Worker Nodes to Aurora PostgreSQL
############################################

resource "aws_vpc_security_group_ingress_rule" "postgresql" {
  security_group_id            = aws_security_group.aurora_sg.id
  referenced_security_group_id = aws_security_group.eks_node_sg.id

  from_port   = 5432
  to_port     = 5432
  ip_protocol = "tcp"
}