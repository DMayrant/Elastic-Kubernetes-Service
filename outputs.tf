
########
# Aurora 
########

output "aurora_cluster_id" {
  description = "Aurora cluster identifier"
  value       = aws_rds_cluster.aurora_cluster.id
}

output "aurora_cluster_arn" {
  description = "Aurora cluster ARN"
  value       = aws_rds_cluster.aurora_cluster.arn
}

output "aurora_writer_endpoint" {
  description = "Aurora read/write cluster endpoint"
  value       = aws_rds_cluster.aurora_cluster.endpoint
}

output "aurora_reader_endpoint" {
  description = "Aurora read-only cluster endpoint"
  value       = aws_rds_cluster.aurora_cluster.reader_endpoint
}

output "aurora_writer_instance_id" {
  description = "Writer instance identifier"
  value       = aws_rds_cluster_instance.aurora_writer.id
}

output "aurora_reader_instance_id" {
  description = "Reader instance identifier"
  value       = aws_rds_cluster_instance.aurora_reader.id
}

output "aurora_port" {
  description = "Database connection port"
  value       = aws_rds_cluster.aurora_cluster.port
}

output "aurora_engine" {
  description = "Database engine"
  value       = aws_rds_cluster.aurora_cluster.engine
}

output "aurora_engine_version" {
  description = "Database engine version"
  value       = aws_rds_cluster.aurora_cluster.engine_version_actual
}

output "aurora_security_group_id" {
  description = "Aurora security group ID"
  value       = aws_security_group.aurora_sg.id
}

output "performance_insights_enabled" {
  description = "Performance Insights status"
  value       = aws_rds_cluster.aurora_cluster.performance_insights_enabled
}

output "performance_insights_retention" {
  description = "Performance data retention in days"
  value       = aws_rds_cluster.aurora_cluster.performance_insights_retention_period
}

output "enhanced_monitoring_interval" {
  description = "Enhanced Monitoring interval in seconds"
  value       = aws_rds_cluster.aurora_cluster.monitoring_interval
}

output "rds_monitoring_role_arn" {
  description = "Enhanced Monitoring IAM role ARN"
  value       = aws_iam_role.rds_monitoring.arn
}

output "cloudwatch_logs_exports" {
  description = "Enabled CloudWatch log exports"
  value       = aws_rds_cluster.aurora_cluster.enabled_cloudwatch_logs_exports
}

######
# EKS
######
output "eks_cluster_name" {
  description = "EKS cluster name"
  value       = aws_eks_cluster.main.name
}

output "eks_cluster_endpoint" {
  description = "Kubernetes API server endpoint"
  value       = aws_eks_cluster.main.endpoint
}

output "eks_cluster_subnet_ids" {
  description = "EKS cluster subnet IDs"
  value       = aws_eks_cluster.main.vpc_config[0].subnet_ids
}

output "eks_cluster_security_group_id" {
  description = "AWS-managed cluster security group ID"
  value       = aws_eks_cluster.main.vpc_config[0].cluster_security_group_id
}

output "eks_custom_security_group_id" {
  description = "Custom EKS security group ID"
  value       = aws_security_group.eks_cluster_sg.id
}

output "eks_public_access_cidrs" {
  description = "Authorized public CIDR ranges"
  value       = aws_eks_cluster.main.vpc_config[0].public_access_cidrs
}

output "eks_enabled_cluster_logs" {
  description = "Enabled EKS control plane logs"
  value       = aws_eks_cluster.main.enabled_cluster_log_types
}

############################################
# Route 53 Nameservers
############################################

output "route53_nameservers" {
  value = aws_route53_zone.main.name_servers
}