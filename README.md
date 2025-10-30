# tf-module-ec2

A production-ready Terraform module for creating AWS EC2 instances with secure defaults, cost optimization, and built-in monitoring.

## Features

- **IMDSv2 Enforced**: Metadata service v2 required by default for enhanced security
- **Encrypted EBS**: Root and additional volumes encrypted by default with KMS support
- **SSM Session Manager**: Built-in IAM role for secure SSH-less access
- **CloudWatch Monitoring**: Automatic recovery and CPU monitoring alarms
- **Cost Optimized**: Graviton support, GP3 volumes, burstable instances as default
- **Flexible Configuration**: Support for multiple ENIs, placement groups, user data
- **EBS Optimization**: Automatically enabled for supported instance types

## Security Defaults

- IMDSv2 required (enforced metadata service security)
- EBS volumes encrypted by default
- No public IP by default
- SSM Session Manager enabled via IAM role
- Source/destination checks enabled (disable only when needed)
- Termination protection optional

## Cost Optimization

- Burstable instances (t3/t4g) as default
- GP3 volumes with 125 MB/s baseline throughput
- Detailed monitoring disabled by default (enabled on demand)
- Graviton (ARM) instance support for 40% cost savings
- Configurable CPU credits for T-series instances

## Usage

### Basic Example

```hcl
module "web_server" {
  source = "./tf-module-ec2"

  name               = "web-server"
  environment        = "production"
  instance_type      = "t3.micro"
  subnet_id          = "subnet-12345678"
  vpc_security_group_ids = ["sg-12345678"]

  tags = {
    Application = "web"
    Owner       = "platform-team"
  }
}
```

### Production Instance with Monitoring

```hcl
module "app_server" {
  source = "./tf-module-ec2"

  name               = "app-server"
  environment        = "production"
  instance_type      = "t3.medium"
  subnet_id          = module.vpc.private_subnet_ids[0]
  vpc_security_group_ids = [aws_security_group.app.id]

  # Storage configuration
  root_block_device = {
    volume_size = 50
    volume_type = "gp3"
    throughput  = 125
    encrypted   = true
  }

  # Additional data volume
  ebs_block_devices = [
    {
      device_name = "/dev/sdf"
      volume_size = 100
      volume_type = "gp3"
      throughput  = 250
      encrypted   = true
    }
  ]

  # Monitoring
  enable_detailed_monitoring = true
  enable_recovery_alarm      = true
  sns_topic_arn              = aws_sns_topic.alerts.arn

  # User data
  user_data = templatefile("${path.module}/user_data.sh", {
    environment = "production"
  })

  tags = {
    Application = "core-app"
    Backup      = "daily"
  }
}
```

### Graviton Instance for Cost Savings

```hcl
module "graviton_instance" {
  source = "./tf-module-ec2"

  name          = "graviton-worker"
  environment   = "production"
  instance_type = "t4g.medium"  # ARM-based Graviton instance

  ami_id    = data.aws_ami.amazon_linux_2023_arm64.id
  subnet_id = module.vpc.private_subnet_ids[0]
  vpc_security_group_ids = [aws_security_group.worker.id]

  # CPU credits for burstable performance
  cpu_credits = "unlimited"

  tags = {
    Workload = "batch-processing"
  }
}
```

### Instance with Custom IAM Role

```hcl
module "custom_iam_instance" {
  source = "./tf-module-ec2"

  name               = "custom-app"
  environment        = "production"
  instance_type      = "t3.small"
  subnet_id          = module.vpc.private_subnet_ids[0]
  vpc_security_group_ids = [aws_security_group.app.id]

  # Use custom IAM instance profile
  create_iam_instance_profile = false
  iam_instance_profile        = aws_iam_instance_profile.custom.name

  tags = {
    Application = "custom-app"
  }
}

resource "aws_iam_instance_profile" "custom" {
  name = "custom-app-profile"
  role = aws_iam_role.custom.name
}

resource "aws_iam_role" "custom" {
  name = "custom-app-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })
}
```

### High-Performance Instance with EBS Optimization

```hcl
module "high_performance" {
  source = "./tf-module-ec2"

  name          = "database-server"
  environment   = "production"
  instance_type = "m5.xlarge"
  subnet_id     = module.vpc.database_subnet_ids[0]
  vpc_security_group_ids = [aws_security_group.database.id]

  # High-performance storage
  root_block_device = {
    volume_size = 100
    volume_type = "gp3"
    iops        = 5000
    throughput  = 500
    encrypted   = true
    kms_key_id  = aws_kms_key.ebs.arn
  }

  # Additional high-performance volume
  ebs_block_devices = [
    {
      device_name = "/dev/sdf"
      volume_size = 500
      volume_type = "gp3"
      iops        = 10000
      throughput  = 750
      encrypted   = true
      kms_key_id  = aws_kms_key.ebs.arn
    }
  ]

  # Enable termination protection
  disable_api_termination = true

  # Detailed monitoring for production database
  enable_detailed_monitoring = true
  enable_recovery_alarm      = true
  sns_topic_arn              = aws_sns_topic.critical_alerts.arn

  tags = {
    Application = "postgresql"
    Criticality = "high"
  }
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| aws | >= 5.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| name | Name of the EC2 instance | `string` | n/a | yes |
| environment | Environment name | `string` | n/a | yes |
| subnet_id | Subnet ID to launch instance in | `string` | n/a | yes |
| instance_type | Instance type to use | `string` | `"t3.micro"` | no |
| ami_id | AMI ID (defaults to latest AL2023) | `string` | `null` | no |
| vpc_security_group_ids | List of security group IDs | `list(string)` | `[]` | no |
| associate_public_ip_address | Associate public IP | `bool` | `false` | no |
| create_iam_instance_profile | Create IAM profile with SSM access | `bool` | `true` | no |
| enable_detailed_monitoring | Enable detailed monitoring | `bool` | `false` | no |
| enable_recovery_alarm | Create CloudWatch recovery alarm | `bool` | `true` | no |
| root_block_device | Root volume configuration | `object` | See variables.tf | no |
| ebs_block_devices | Additional EBS volumes | `list(object)` | `[]` | no |
| user_data | User data script | `string` | `null` | no |
| tags | Map of tags | `map(string)` | `{}` | no |

See [variables.tf](./variables.tf) for complete list of inputs.

## Outputs

| Name | Description |
|------|-------------|
| instance_id | The ID of the instance |
| instance_arn | The ARN of the instance |
| private_ip | The private IP address |
| public_ip | The public IP address (if applicable) |
| iam_role_arn | The ARN of the IAM role |
| ebs_volume_ids | Map of EBS volume IDs |

See [outputs.tf](./outputs.tf) for complete list of outputs.

## SSM Session Manager

The module automatically creates an IAM role with SSM Session Manager permissions, enabling secure access without SSH keys:

```bash
# Connect to instance via Session Manager
aws ssm start-session --target i-1234567890abcdef0

# Port forwarding
aws ssm start-session \
  --target i-1234567890abcdef0 \
  --document-name AWS-StartPortForwardingSession \
  --parameters '{"portNumber":["80"],"localPortNumber":["8080"]}'
```

## CloudWatch Monitoring

The module creates two CloudWatch alarms by default:

1. **Status Check Alarm**: Triggers EC2 instance recovery on system status check failure
2. **CPU Alarm**: Alerts when CPU utilization exceeds 80%

To receive notifications, provide an SNS topic ARN:

```hcl
module "ec2" {
  source = "./tf-module-ec2"
  # ...
  enable_recovery_alarm = true
  sns_topic_arn         = aws_sns_topic.alerts.arn
}
```

## EBS Volumes

### Root Volume

The root volume is encrypted by default with GP3 as the default type:

```hcl
root_block_device = {
  volume_size = 20
  volume_type = "gp3"
  throughput  = 125  # MB/s
  encrypted   = true
}
```

### Additional Volumes

Add additional EBS volumes as needed:

```hcl
ebs_block_devices = [
  {
    device_name = "/dev/sdf"
    volume_size = 100
    volume_type = "gp3"
    iops        = 5000
    throughput  = 250
    encrypted   = true
  }
]
```

## Instance Types

### Recommended Instance Types

**Development/Testing:**
- `t3.micro` / `t4g.micro` - Minimal workloads
- `t3.small` / `t4g.small` - Light applications

**Production:**
- `t3.medium` / `t4g.medium` - Web servers, app servers
- `m5.large` / `m6i.large` - General purpose
- `c5.large` / `c6i.large` - Compute optimized
- `r5.large` / `r6i.large` - Memory optimized

**Cost Savings (Graviton ARM):**
- `t4g.*` - Burstable (up to 40% savings)
- `m6g.*` - General purpose
- `c6g.*` - Compute optimized
- `r6g.*` - Memory optimized

## Best Practices

1. **Use Private Subnets**: Launch instances in private subnets, use SSM for access
2. **Enable Encryption**: Always encrypt EBS volumes with KMS
3. **Tag Everything**: Use consistent tagging for cost allocation
4. **Monitor Resources**: Enable CloudWatch alarms for critical instances
5. **Use GP3 Volumes**: GP3 offers better performance and cost than GP2
6. **Consider Graviton**: ARM instances provide significant cost savings
7. **Backup Strategy**: Use AWS Backup or snapshot schedules
8. **Security Groups**: Apply principle of least privilege

## Module Structure

```
tf-module-ec2/
├── main.tf          # EC2 instance resource
├── ebs.tf           # Additional EBS volumes
├── iam.tf           # IAM role and instance profile
├── monitoring.tf    # CloudWatch alarms
├── locals.tf        # Local values and data sources
├── variables.tf     # Input variables
├── outputs.tf       # Output values
├── versions.tf      # Provider version constraints
└── README.md        # This file
```

## License

MIT

## Author

Generated with Claude Code
