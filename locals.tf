data "aws_region" "current" {}

data "aws_ami" "amazon_linux_2023" {
  count = var.ami_id == null ? 1 : 0

  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

locals {
  ami_id = var.ami_id != null ? var.ami_id : data.aws_ami.amazon_linux_2023[0].id

  # Determine if instance type supports EBS optimization
  ebs_optimized = var.ebs_optimized != null ? var.ebs_optimized : can(regex("^(t3|t3a|t4g|m5|m5a|m5n|m6|m6a|m6i|m6in|m7|c5|c5a|c5n|c6|c6a|c6i|c6in|c7|r5|r5a|r5n|r6|r6a|r6i|r6in|r7|i3|i4|d3|d3en)", var.instance_type))

  # Determine if instance type is burstable
  is_burstable = can(regex("^t[2-4]", var.instance_type))

  # Common tags
  common_tags = merge(
    var.tags,
    {
      Environment = var.environment
      ManagedBy   = "Terraform"
      Module      = "tf-module-ec2"
      Name        = var.name
    }
  )

  # Instance profile name
  instance_profile_name = var.iam_instance_profile != null ? var.iam_instance_profile : (var.create_iam_instance_profile ? aws_iam_instance_profile.this[0].name : null)
}
