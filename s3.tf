resource "aws_s3_bucket" "alb_logs" {
  bucket = "eks-alb-logs-${data.aws_caller_identity.iam_current.account_id}-${var.env}"

  tags = {
    Name        = "ALB-Access-Logs"
    Environment = var.env
  }
}

resource "aws_s3_bucket_public_access_block" "alb_logs" {
  bucket = aws_s3_bucket.alb_logs.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "alb_logs" {
  bucket = aws_s3_bucket.alb_logs.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_versioning" "alb_logs" {
  bucket = aws_s3_bucket.alb_logs.id

  versioning_configuration {
    status = "Enabled"
  }
}

############################################
# VPC Flow Logs S3 Bucket
############################################

resource "aws_s3_bucket" "vpc_logs" {
  bucket = "eks-vpc-flow-logs-${data.aws_caller_identity.iam_current.account_id}-${var.env}"

  tags = {
    Name        = "VPC-Flow-Logs"
    Environment = var.env
  }
}

resource "aws_s3_bucket_public_access_block" "vpc_logs" {
  bucket = aws_s3_bucket.vpc_logs.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "vpc_logs" {
  bucket = aws_s3_bucket.vpc_logs.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}