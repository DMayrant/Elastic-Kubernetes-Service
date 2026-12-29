############################################
# Application Load Balancer
############################################

resource "aws_lb" "alb" {
  name               = "eks-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_sg.id]
  subnets            = aws_subnet.public_subnet[*].id

  enable_deletion_protection = false
  drop_invalid_header_fields = true
  enable_http2               = true
  desync_mitigation_mode     = "strictest"
  idle_timeout               = 60

  # S3 Access Logging
  access_logs {
    bucket  = aws_s3_bucket.alb_logs.id
    prefix  = "alb"
    enabled = true
  }

  depends_on = [
    aws_s3_bucket_policy.alb_logs_policy
  ]

  tags = {
    Name        = "EKS-ALB"
    Environment = var.env
  }
}

############################################
# HTTPS Target Group
############################################

resource "aws_lb_target_group" "eks_https" {
  name        = "eks-https-tg"
  port        = 30443
  protocol    = "HTTPS"
  target_type = "instance"
  vpc_id      = aws_vpc.main_vpc.id

  deregistration_delay = 30

  # HTTPS Health Checks
  health_check {
    enabled             = true
    protocol            = "HTTPS"
    port                = "traffic-port"
    path                = "/health"
    healthy_threshold   = 2
    unhealthy_threshold = 3
    timeout             = 5
    interval            = 30
    matcher             = "200"
  }

  tags = {
    Name        = "EKS-HTTPS-TargetGroup"
    Environment = var.env
  }
}

############################################
# HTTPS Listener
############################################

resource "aws_lb_listener" "https" {
  load_balancer_arn = aws_lb.alb.arn
  port              = 443
  protocol          = "HTTPS"

  ssl_policy      = "ELBSecurityPolicy-TLS13-1-2-2021-06"
  certificate_arn = aws_acm_certificate_validation.alb_cert.certificate_arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.eks_https.arn
  }
}