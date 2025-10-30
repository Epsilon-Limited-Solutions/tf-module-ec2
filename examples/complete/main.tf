provider "aws" {
  region = var.region
}

# Get the VPC and subnets (assuming VPC module has been deployed)
data "aws_vpc" "main" {
  filter {
    name   = "tag:Name"
    values = ["${var.environment}-vpc"]
  }
}

data "aws_subnets" "private" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.main.id]
  }

  filter {
    name   = "tag:Tier"
    values = ["private"]
  }
}

# Security Group for Web Server
resource "aws_security_group" "web" {
  description = "Security group for web server"
  name        = "${var.environment}-web-sg"
  vpc_id      = data.aws_vpc.main.id

  ingress {
    cidr_blocks = ["10.0.0.0/8"]
    description = "HTTP from VPC"
    from_port   = 80
    protocol    = "tcp"
    to_port     = 80
  }

  ingress {
    cidr_blocks = ["10.0.0.0/8"]
    description = "HTTPS from VPC"
    from_port   = 443
    protocol    = "tcp"
    to_port     = 443
  }

  egress {
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow all outbound"
    from_port   = 0
    protocol    = "-1"
    to_port     = 0
  }

  tags = {
    Environment = var.environment
    Name        = "${var.environment}-web-sg"
  }
}

# SNS Topic for Alerts
resource "aws_sns_topic" "alerts" {
  name = "${var.environment}-ec2-alerts"

  tags = {
    Environment = var.environment
  }
}

# Basic Web Server
module "web_server" {
  source = "../../"

  environment        = var.environment
  instance_type      = "t3.micro"
  name               = "${var.environment}-web"
  subnet_id          = data.aws_subnets.private.ids[0]
  vpc_security_group_ids = [aws_security_group.web.id]

  # Enable monitoring
  enable_detailed_monitoring = false
  enable_recovery_alarm      = true
  sns_topic_arn              = aws_sns_topic.alerts.arn

  # User data to install nginx
  user_data = <<-EOF
              #!/bin/bash
              yum update -y
              yum install -y nginx
              systemctl start nginx
              systemctl enable nginx
              EOF

  tags = {
    Application = "nginx"
    Owner       = "platform-team"
  }
}

# Application Server with Additional Storage
module "app_server" {
  source = "../../"

  environment        = var.environment
  instance_type      = "t3.small"
  name               = "${var.environment}-app"
  subnet_id          = data.aws_subnets.private.ids[1]
  vpc_security_group_ids = [aws_security_group.web.id]

  # Custom root volume
  root_block_device = {
    delete_on_termination = true
    encrypted             = true
    throughput            = 125
    volume_size           = 30
    volume_type           = "gp3"
  }

  # Additional data volume
  ebs_block_devices = [
    {
      delete_on_termination = true
      device_name           = "/dev/sdf"
      encrypted             = true
      throughput            = 250
      volume_size           = 50
      volume_type           = "gp3"
    }
  ]

  # Monitoring
  enable_recovery_alarm = true
  sns_topic_arn         = aws_sns_topic.alerts.arn

  tags = {
    Application = "app-server"
    Owner       = "platform-team"
  }
}

# Graviton-based Worker for Cost Savings
module "graviton_worker" {
  source = "../../"

  environment   = var.environment
  instance_type = "t4g.micro"  # ARM-based Graviton
  name          = "${var.environment}-worker"
  subnet_id     = data.aws_subnets.private.ids[0]
  vpc_security_group_ids = [aws_security_group.web.id]

  # Unlimited CPU credits for consistent performance
  cpu_credits = "unlimited"

  # Use ARM-compatible AMI
  ami_id = data.aws_ami.amazon_linux_2023_arm64.id

  tags = {
    Application = "background-worker"
    Owner       = "platform-team"
  }
}

# Data source for ARM AMI
data "aws_ami" "amazon_linux_2023_arm64" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-arm64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}
