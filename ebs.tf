# Additional EBS Volumes
resource "aws_ebs_volume" "this" {
  for_each = { for idx, device in var.ebs_block_devices : idx => device }

  availability_zone = aws_instance.this.availability_zone
  encrypted         = each.value.encrypted
  iops              = each.value.iops
  kms_key_id        = each.value.kms_key_id
  size              = each.value.volume_size
  throughput        = each.value.throughput
  type              = each.value.volume_type

  tags = merge(
    local.common_tags,
    {
      Name = "${var.name}-${each.value.device_name}"
    }
  )
}

# EBS Volume Attachments
resource "aws_volume_attachment" "this" {
  for_each = { for idx, device in var.ebs_block_devices : idx => device }

  device_name = each.value.device_name
  instance_id = aws_instance.this.id
  volume_id   = aws_ebs_volume.this[each.key].id
}
