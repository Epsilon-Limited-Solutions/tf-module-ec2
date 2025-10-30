# EC2 Instance
resource "aws_instance" "this" {
  ami                         = local.ami_id
  associate_public_ip_address = var.associate_public_ip_address
  availability_zone           = var.availability_zone
  disable_api_termination     = var.disable_api_termination
  ebs_optimized               = local.ebs_optimized
  iam_instance_profile        = local.instance_profile_name
  instance_type               = var.instance_type
  key_name                    = var.key_name
  monitoring                  = var.enable_detailed_monitoring
  placement_group             = var.placement_group
  private_ip                  = var.private_ip
  secondary_private_ips       = var.secondary_private_ips
  source_dest_check           = var.source_dest_check
  subnet_id                   = var.subnet_id
  tenancy                     = var.tenancy
  user_data                   = var.user_data
  user_data_replace_on_change = var.user_data_replace_on_change
  vpc_security_group_ids      = var.vpc_security_group_ids

  # Root block device with encryption enabled by default
  root_block_device {
    delete_on_termination = var.root_block_device.delete_on_termination
    encrypted             = var.root_block_device.encrypted
    iops                  = var.root_block_device.iops
    kms_key_id            = var.root_block_device.kms_key_id
    throughput            = var.root_block_device.throughput
    volume_size           = var.root_block_device.volume_size
    volume_type           = var.root_block_device.volume_type

    tags = merge(
      local.common_tags,
      {
        Name = "${var.name}-root"
      }
    )
  }

  # Metadata options - IMDSv2 required by default
  metadata_options {
    http_endpoint               = var.metadata_options.http_endpoint
    http_put_response_hop_limit = var.metadata_options.http_put_response_hop_limit
    http_tokens                 = var.metadata_options.http_tokens
    instance_metadata_tags      = var.metadata_options.instance_metadata_tags
  }

  # Credit specification for burstable instances
  dynamic "credit_specification" {
    for_each = local.is_burstable ? [1] : []

    content {
      cpu_credits = var.cpu_credits
    }
  }

  tags = local.common_tags

  lifecycle {
    ignore_changes = [
      ami,
      user_data,
    ]
  }
}
