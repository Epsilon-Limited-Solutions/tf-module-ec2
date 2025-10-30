# IAM Role for EC2 Instance
resource "aws_iam_role" "this" {
  count = var.create_iam_instance_profile ? 1 : 0

  assume_role_policy = jsonencode({
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
    Version = "2012-10-17"
  })

  name = "${var.name}-instance-role"

  tags = merge(
    local.common_tags,
    {
      Name = "${var.name}-instance-role"
    }
  )
}

# Attach SSM Managed Instance Core Policy for Session Manager
resource "aws_iam_role_policy_attachment" "ssm" {
  count = var.create_iam_instance_profile ? 1 : 0

  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
  role       = aws_iam_role.this[0].name
}

# Attach CloudWatch Agent Policy for metrics and logs
resource "aws_iam_role_policy_attachment" "cloudwatch" {
  count = var.create_iam_instance_profile ? 1 : 0

  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
  role       = aws_iam_role.this[0].name
}

# IAM Instance Profile
resource "aws_iam_instance_profile" "this" {
  count = var.create_iam_instance_profile ? 1 : 0

  name = "${var.name}-instance-profile"
  role = aws_iam_role.this[0].name

  tags = merge(
    local.common_tags,
    {
      Name = "${var.name}-instance-profile"
    }
  )
}
