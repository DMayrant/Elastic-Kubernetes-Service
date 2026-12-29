############################################
# SNS Alarm Notifications
############################################

resource "aws_sns_topic" "cloudwatch_alerts" {
  name = "cloudwatch-alerts-${var.env}"

  tags = {
    Environment = var.env
  }
}

############################################
# EKS Control Plane Logs
############################################

resource "aws_cloudwatch_log_group" "eks_control_plane" {
  name              = "/aws/eks/${var.eks_cluster_name}/cluster"
  retention_in_days = 30

  tags = {
    Name        = "EKS-Control-Plane-Logs"
    Environment = var.env
  }
}

############################################
# SSM Session Manager Logs
############################################

resource "aws_cloudwatch_log_group" "ssm_sessions" {
  name              = "/aws/ssm/session-manager-${var.env}"
  retention_in_days = 30

  tags = {
    Name        = "SSM-Session-Logs"
    Environment = var.env
  }
}

############################################
# EKS Worker Node CPU Utilization
############################################

resource "aws_cloudwatch_metric_alarm" "eks_cpu" {
  alarm_name          = "eks-high-cpu-${var.env}"
  alarm_description   = "Average EKS worker node CPU exceeds 80%"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  threshold           = 80
  period              = 300
  statistic           = "Average"

  namespace   = "AWS/EC2"
  metric_name = "CPUUtilization"

  dimensions = {
    AutoScalingGroupName = aws_eks_node_group.default.resources[0].autoscaling_groups[0].name
  }

  alarm_actions      = [aws_sns_topic.cloudwatch_alerts.arn]
  treat_missing_data = "missing"
}

############################################
# ALB Unhealthy Targets
############################################

resource "aws_cloudwatch_metric_alarm" "alb_unhealthy_targets" {
  alarm_name          = "alb-unhealthy-targets-${var.env}"
  alarm_description   = "ALB has unhealthy backend targets"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  threshold           = 1
  period              = 60
  statistic           = "Maximum"

  namespace   = "AWS/ApplicationELB"
  metric_name = "UnHealthyHostCount"

  dimensions = {
    LoadBalancer = aws_lb.alb.arn_suffix
    TargetGroup  = aws_lb_target_group.eks_https.arn_suffix
  }

  alarm_actions      = [aws_sns_topic.cloudwatch_alerts.arn]
  treat_missing_data = "notBreaching"
}

############################################
# ALB HTTP 5XX Errors
############################################

resource "aws_cloudwatch_metric_alarm" "alb_5xx" {
  alarm_name          = "alb-5xx-errors-${var.env}"
  alarm_description   = "ALB is generating HTTP 5XX errors"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  threshold           = 5
  period              = 60
  statistic           = "Sum"

  namespace   = "AWS/ApplicationELB"
  metric_name = "HTTPCode_ELB_5XX_Count"

  dimensions = {
    LoadBalancer = aws_lb.alb.arn_suffix
  }

  alarm_actions      = [aws_sns_topic.cloudwatch_alerts.arn]
  treat_missing_data = "notBreaching"
}

############################################
# ALB Backend TLS Negotiation Errors
############################################

resource "aws_cloudwatch_metric_alarm" "alb_tls_errors" {
  alarm_name          = "alb-tls-errors-${var.env}"
  alarm_description   = "ALB failed to establish TLS with backend targets"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  threshold           = 1
  period              = 60
  statistic           = "Sum"

  namespace   = "AWS/ApplicationELB"
  metric_name = "TargetTLSNegotiationErrorCount"

  dimensions = {
    LoadBalancer = aws_lb.alb.arn_suffix
    TargetGroup  = aws_lb_target_group.eks_https.arn_suffix
  }

  alarm_actions      = [aws_sns_topic.cloudwatch_alerts.arn]
  treat_missing_data = "notBreaching"
}

############################################
# Aurora Writer and Reader CPU
############################################

resource "aws_cloudwatch_metric_alarm" "aurora_cpu" {
  for_each = {
    writer = aws_rds_cluster_instance.aurora_writer.identifier
    reader = aws_rds_cluster_instance.aurora_reader.identifier
  }

  alarm_name          = "aurora-${each.key}-high-cpu-${var.env}"
  alarm_description   = "Aurora CPU utilization exceeds 80%"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  threshold           = 80
  period              = 300
  statistic           = "Average"

  namespace   = "AWS/RDS"
  metric_name = "CPUUtilization"

  dimensions = {
    DBInstanceIdentifier = each.value
  }

  alarm_actions      = [aws_sns_topic.cloudwatch_alerts.arn]
  treat_missing_data = "missing"
}

############################################
# Aurora Writer and Reader Available Memory
############################################

resource "aws_cloudwatch_metric_alarm" "aurora_memory" {
  for_each = {
    writer = aws_rds_cluster_instance.aurora_writer.identifier
    reader = aws_rds_cluster_instance.aurora_reader.identifier
  }

  alarm_name          = "aurora-${each.key}-low-memory-${var.env}"
  alarm_description   = "Aurora available memory below 512 MiB"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 2
  threshold           = 536870912
  period              = 300
  statistic           = "Average"

  namespace   = "AWS/RDS"
  metric_name = "FreeableMemory"

  dimensions = {
    DBInstanceIdentifier = each.value
  }

  alarm_actions      = [aws_sns_topic.cloudwatch_alerts.arn]
  treat_missing_data = "missing"
}