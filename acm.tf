############################################
# TLS Private Key
############################################

resource "tls_private_key" "alb" {
  algorithm = "RSA"
  rsa_bits  = 2048
}

############################################
# Self-Signed TLS Certificate
############################################

resource "tls_self_signed_cert" "alb" {
  private_key_pem = tls_private_key.alb.private_key_pem

  subject {
    common_name  = "eks-lab.test"
    organization = "EKS-Lab"
  }

  dns_names = ["eks-lab.test"]

  validity_period_hours = 8760

  allowed_uses = [
    "key_encipherment",
    "digital_signature",
    "server_auth"
  ]
}

############################################
# ACM Certificate
############################################

resource "aws_acm_certificate" "alb_cert" {
  private_key      = tls_private_key.alb.private_key_pem
  certificate_body = tls_self_signed_cert.alb.cert_pem

  lifecycle {
    create_before_destroy = true
  }

  tags = {
    Name        = "ALB-Certificate-${var.env}"
    Environment = var.env
  }
}