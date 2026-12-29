resource "aws_rds_cluster" "aurora_cluster" {
  cluster_identifier      = "aurora-cluster-${var.env}"
  engine                  = var.engine
  engine_mode             = "provisioned"
  master_username         = var.db_username
  master_password         = var.db_password
  db_subnet_group_name    = aws_db_subnet_group.aurora_subnet_group.name
  vpc_security_group_ids  = [aws_security_group.aurora_sg.id]
  storage_encrypted       = true
  deletion_protection     = false
  skip_final_snapshot     = true
  backup_retention_period = 7
  apply_immediately       = true

  # Advanced Database Insights
  database_insights_mode                = "advanced"
  performance_insights_enabled          = true
  performance_insights_retention_period = 465

  # Enhanced Monitoring
  monitoring_interval = 60
  monitoring_role_arn = aws_iam_role.rds_monitoring.arn

  # CloudWatch Logs
  enabled_cloudwatch_logs_exports = ["postgresql"]

  depends_on = [
    aws_iam_role_policy_attachment.rds_monitoring
  ]

  tags = {
    Name        = "Aurora-Cluster"
    Environment = var.env
  }
}

resource "aws_rds_cluster_instance" "aurora_writer" {
  identifier           = "aurora-writer-${var.env}"
  cluster_identifier   = aws_rds_cluster.aurora_cluster.id
  instance_class       = "db.t3.medium"
  engine               = aws_rds_cluster.aurora_cluster.engine
  publicly_accessible  = false
  db_subnet_group_name = aws_db_subnet_group.aurora_subnet_group.name

  # Enhanced Monitoring
  monitoring_interval = aws_rds_cluster.aurora_cluster.monitoring_interval
  monitoring_role_arn = aws_rds_cluster.aurora_cluster.monitoring_role_arn

  tags = {
    Name        = "Aurora-Writer"
    Environment = var.env
  }
}

resource "aws_rds_cluster_instance" "aurora_reader" {
  identifier           = "aurora-reader-${var.env}"
  cluster_identifier   = aws_rds_cluster.aurora_cluster.id
  instance_class       = "db.t3.medium"
  engine               = aws_rds_cluster.aurora_cluster.engine
  publicly_accessible  = false
  db_subnet_group_name = aws_db_subnet_group.aurora_subnet_group.name

  # Enhanced Monitoring
  monitoring_interval = aws_rds_cluster.aurora_cluster.monitoring_interval
  monitoring_role_arn = aws_rds_cluster.aurora_cluster.monitoring_role_arn

  tags = {
    Name        = "Aurora-Reader"
    Environment = var.env
  }
}

###########
# RDS Subnet
###########

resource "aws_db_subnet_group" "aurora_subnet_group" {
  name        = "aurora-subnet-group-${var.env}"
  description = "Private subnets for Aurora PostgreSQL"

  subnet_ids = aws_subnet.private_subnet[*].id

  tags = {
    Name        = "Aurora-Subnet-Group"
    Environment = var.env
  }
}