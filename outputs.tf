# Instance Outputs
output "instance_id" {
  description = "The ID of the instance"
  value       = aws_instance.this.id
}

output "instance_arn" {
  description = "The ARN of the instance"
  value       = aws_instance.this.arn
}

output "instance_state" {
  description = "The state of the instance"
  value       = aws_instance.this.instance_state
}

output "instance_type" {
  description = "The instance type"
  value       = aws_instance.this.instance_type
}

output "availability_zone" {
  description = "The availability zone of the instance"
  value       = aws_instance.this.availability_zone
}

# Network Outputs
output "private_ip" {
  description = "The private IP address assigned to the instance"
  value       = aws_instance.this.private_ip
}

output "public_ip" {
  description = "The public IP address assigned to the instance, if applicable"
  value       = aws_instance.this.public_ip
}

output "private_dns" {
  description = "The private DNS name assigned to the instance"
  value       = aws_instance.this.private_dns
}

output "public_dns" {
  description = "The public DNS name assigned to the instance"
  value       = aws_instance.this.public_dns
}

output "primary_network_interface_id" {
  description = "The ID of the instance's primary network interface"
  value       = aws_instance.this.primary_network_interface_id
}

# Volume Outputs
output "root_block_device_volume_id" {
  description = "The volume ID of the root block device"
  value       = try(aws_instance.this.root_block_device[0].volume_id, null)
}

output "ebs_volume_ids" {
  description = "Map of EBS volume IDs"
  value       = { for k, v in aws_ebs_volume.this : k => v.id }
}

output "ebs_volume_arns" {
  description = "Map of EBS volume ARNs"
  value       = { for k, v in aws_ebs_volume.this : k => v.arn }
}

# IAM Outputs
output "iam_role_arn" {
  description = "The ARN of the IAM role"
  value       = var.create_iam_instance_profile ? aws_iam_role.this[0].arn : null
}

output "iam_role_name" {
  description = "The name of the IAM role"
  value       = var.create_iam_instance_profile ? aws_iam_role.this[0].name : null
}

output "iam_instance_profile_arn" {
  description = "The ARN of the IAM instance profile"
  value       = var.create_iam_instance_profile ? aws_iam_instance_profile.this[0].arn : null
}

output "iam_instance_profile_name" {
  description = "The name of the IAM instance profile"
  value       = local.instance_profile_name
}

# Monitoring Outputs
output "status_check_alarm_arn" {
  description = "The ARN of the status check CloudWatch alarm"
  value       = var.enable_recovery_alarm ? aws_cloudwatch_metric_alarm.status_check[0].arn : null
}

output "cpu_alarm_arn" {
  description = "The ARN of the CPU utilization CloudWatch alarm"
  value       = var.enable_recovery_alarm ? aws_cloudwatch_metric_alarm.cpu[0].arn : null
}
