variable "ami_id" {
  description = "AMI ID to use for the instance. If not specified, will use latest Amazon Linux 2023"
  type        = string
  default     = null
}

variable "associate_public_ip_address" {
  description = "Associate a public IP address with the instance"
  type        = bool
  default     = false
}

variable "availability_zone" {
  description = "Availability zone for the instance"
  type        = string
  default     = null
}

variable "cpu_credits" {
  description = "Credit option for CPU usage (unlimited or standard)"
  type        = string
  default     = "standard"

  validation {
    condition     = contains(["standard", "unlimited"], var.cpu_credits)
    error_message = "CPU credits must be 'standard' or 'unlimited'."
  }
}

variable "create_iam_instance_profile" {
  description = "Whether to create IAM instance profile with SSM access"
  type        = bool
  default     = true
}

variable "disable_api_termination" {
  description = "Enable EC2 Instance Termination Protection"
  type        = bool
  default     = false
}

variable "ebs_block_devices" {
  description = "Additional EBS block devices to attach to the instance"
  type = list(object({
    device_name           = string
    volume_size           = number
    volume_type           = string
    iops                  = optional(number)
    throughput            = optional(number)
    encrypted             = optional(bool, true)
    kms_key_id            = optional(string)
    delete_on_termination = optional(bool, true)
  }))
  default = []
}

variable "ebs_optimized" {
  description = "Enable EBS optimization"
  type        = bool
  default     = null
}

variable "enable_detailed_monitoring" {
  description = "Enable detailed monitoring (additional charges apply)"
  type        = bool
  default     = false
}

variable "enable_recovery_alarm" {
  description = "Create CloudWatch alarm for automatic recovery"
  type        = bool
  default     = true
}

variable "environment" {
  description = "Environment name (e.g., production, staging, development)"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.environment))
    error_message = "Environment must contain only lowercase letters, numbers, and hyphens."
  }
}

variable "iam_instance_profile" {
  description = "IAM instance profile name to attach. If not specified and create_iam_instance_profile is true, will create one"
  type        = string
  default     = null
}

variable "instance_type" {
  description = "Instance type to use"
  type        = string
  default     = "t3.micro"
}

variable "key_name" {
  description = "SSH key pair name"
  type        = string
  default     = null
}

variable "metadata_options" {
  description = "Metadata options for the instance (IMDSv2)"
  type = object({
    http_endpoint               = optional(string, "enabled")
    http_tokens                 = optional(string, "required")
    http_put_response_hop_limit = optional(number, 1)
    instance_metadata_tags      = optional(string, "disabled")
  })
  default = {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
    instance_metadata_tags      = "disabled"
  }
}

variable "name" {
  description = "Name of the EC2 instance"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.name))
    error_message = "Name must contain only lowercase letters, numbers, and hyphens."
  }
}

variable "placement_group" {
  description = "Placement group for the instance"
  type        = string
  default     = null
}

variable "private_ip" {
  description = "Private IP address to associate with the instance"
  type        = string
  default     = null
}

variable "root_block_device" {
  description = "Root block device configuration"
  type = object({
    volume_size           = optional(number, 20)
    volume_type           = optional(string, "gp3")
    iops                  = optional(number)
    throughput            = optional(number, 125)
    encrypted             = optional(bool, true)
    kms_key_id            = optional(string)
    delete_on_termination = optional(bool, true)
  })
  default = {
    delete_on_termination = true
    encrypted             = true
    throughput            = 125
    volume_size           = 20
    volume_type           = "gp3"
  }
}

variable "secondary_private_ips" {
  description = "List of secondary private IP addresses"
  type        = list(string)
  default     = []
}

variable "sns_topic_arn" {
  description = "SNS topic ARN for CloudWatch alarm notifications"
  type        = string
  default     = null
}

variable "source_dest_check" {
  description = "Enable source/destination checking"
  type        = bool
  default     = true
}

variable "subnet_id" {
  description = "Subnet ID to launch the instance in"
  type        = string
}

variable "tags" {
  description = "A map of tags to add to all resources"
  type        = map(string)
  default     = {}
}

variable "tenancy" {
  description = "Tenancy of the instance (default, dedicated, or host)"
  type        = string
  default     = "default"

  validation {
    condition     = contains(["default", "dedicated", "host"], var.tenancy)
    error_message = "Tenancy must be 'default', 'dedicated', or 'host'."
  }
}

variable "user_data" {
  description = "User data script to run on instance launch"
  type        = string
  default     = null
}

variable "user_data_replace_on_change" {
  description = "Replace the instance when user data changes"
  type        = bool
  default     = false
}

variable "vpc_security_group_ids" {
  description = "List of security group IDs to attach to the instance"
  type        = list(string)
  default     = []
}
