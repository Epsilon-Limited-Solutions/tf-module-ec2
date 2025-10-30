# Web Server Outputs
output "web_server_id" {
  description = "ID of the web server instance"
  value       = module.web_server.instance_id
}

output "web_server_private_ip" {
  description = "Private IP of the web server"
  value       = module.web_server.private_ip
}

# App Server Outputs
output "app_server_id" {
  description = "ID of the app server instance"
  value       = module.app_server.instance_id
}

output "app_server_private_ip" {
  description = "Private IP of the app server"
  value       = module.app_server.private_ip
}

output "app_server_ebs_volumes" {
  description = "EBS volume IDs for app server"
  value       = module.app_server.ebs_volume_ids
}

# Graviton Worker Outputs
output "graviton_worker_id" {
  description = "ID of the Graviton worker instance"
  value       = module.graviton_worker.instance_id
}

output "graviton_worker_private_ip" {
  description = "Private IP of the Graviton worker"
  value       = module.graviton_worker.private_ip
}

# SNS Topic
output "sns_topic_arn" {
  description = "ARN of the SNS topic for alerts"
  value       = aws_sns_topic.alerts.arn
}
