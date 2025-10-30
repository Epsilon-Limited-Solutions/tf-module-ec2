# CloudWatch Alarm for Instance Status Check
resource "aws_cloudwatch_metric_alarm" "status_check" {
  count = var.enable_recovery_alarm ? 1 : 0

  actions_enabled     = true
  alarm_actions       = compact([var.sns_topic_arn, "arn:aws:automate:${data.aws_region.current.name}:ec2:recover"])
  alarm_description   = "Trigger recovery when instance status check fails"
  alarm_name          = "${var.name}-status-check-failed"
  comparison_operator = "GreaterThanThreshold"
  datapoints_to_alarm = 2
  dimensions = {
    InstanceId = aws_instance.this.id
  }
  evaluation_periods        = 2
  insufficient_data_actions = []
  metric_name               = "StatusCheckFailed_System"
  namespace                 = "AWS/EC2"
  period                    = 60
  statistic                 = "Maximum"
  threshold                 = 0
  treat_missing_data        = "notBreaching"

  tags = merge(
    local.common_tags,
    {
      Name = "${var.name}-status-check-alarm"
    }
  )
}

# CloudWatch Alarm for CPU Utilization
resource "aws_cloudwatch_metric_alarm" "cpu" {
  count = var.enable_recovery_alarm ? 1 : 0

  actions_enabled     = true
  alarm_actions       = compact([var.sns_topic_arn])
  alarm_description   = "Trigger alarm when CPU exceeds 80%"
  alarm_name          = "${var.name}-high-cpu"
  comparison_operator = "GreaterThanThreshold"
  datapoints_to_alarm = 2
  dimensions = {
    InstanceId = aws_instance.this.id
  }
  evaluation_periods        = 2
  insufficient_data_actions = []
  metric_name               = "CPUUtilization"
  namespace                 = "AWS/EC2"
  period                    = 300
  statistic                 = "Average"
  threshold                 = 80
  treat_missing_data        = "notBreaching"

  tags = merge(
    local.common_tags,
    {
      Name = "${var.name}-cpu-alarm"
    }
  )
}
