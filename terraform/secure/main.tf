# Secure Terraform Configuration for EC2 Instance
# This configuration demonstrates security best practices

terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

# Variables for better configuration management
variable "allowed_ssh_cidr" {
  description = "CIDR block allowed to access SSH (should be restricted)"
  type        = string
  default     = "10.0.0.0/8" # Replace with your actual IP or VPN CIDR
}

variable "kms_key_id" {
  description = "KMS key ID for encryption"
  type        = string
  default     = "" # Should be provided
}

# VPC for the security group (required for demonstration)
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "secure-vpc"
  }
}

# Security group with restricted access
resource "aws_security_group" "secure_sg" {
  name        = "secure-web-sg"
  description = "Secure security group with restricted access"
  vpc_id      = aws_vpc.main.id

  # Good: SSH restricted to specific CIDR
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ssh_cidr]
    description = "SSH from trusted network only"
  }

  # Good: HTTP/HTTPS only (no RDP)
  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "HTTPS from internet"
  }

  # Good: Specific egress rules to VPC endpoints and specific services
  egress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [aws_vpc.main.cidr_block]
    description = "HTTPS outbound to VPC"
  }

  egress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = [aws_vpc.main.cidr_block]
    description = "HTTP outbound to VPC"
  }

  tags = {
    Name        = "secure-sg"
    Environment = "production"
  }
}

# IAM role for EC2 instance
resource "aws_iam_role" "ec2_role" {
  name = "secure-ec2-role"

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

  tags = {
    Name = "secure-ec2-role"
  }
}

# IAM instance profile
resource "aws_iam_instance_profile" "ec2_profile" {
  name = "secure-ec2-profile"
  role = aws_iam_role.ec2_role.name
}

# IAM policy for accessing secrets
resource "aws_iam_role_policy" "secrets_policy" {
  name = "secrets-access-policy"
  role = aws_iam_role.ec2_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "secretsmanager:GetSecretValue",
          "secretsmanager:DescribeSecret"
        ]
        Resource = aws_secretsmanager_secret.db_credentials.arn
      }
    ]
  })
}

# KMS key for Secrets Manager
resource "aws_kms_key" "secrets_key" {
  description             = "KMS key for Secrets Manager encryption"
  deletion_window_in_days = 10
  enable_key_rotation     = true

  tags = {
    Name = "secrets-manager-key"
  }
}

resource "aws_kms_alias" "secrets_key_alias" {
  name          = "alias/secrets-manager-key"
  target_key_id = aws_kms_key.secrets_key.key_id
}

# Secrets Manager for sensitive data
resource "aws_secretsmanager_secret" "db_credentials" {
  name                    = "secure-db-credentials-${random_id.suffix.hex}"
  description             = "Database credentials"
  recovery_window_in_days = 7
  kms_key_id              = aws_kms_key.secrets_key.arn

  tags = {
    Name = "db-credentials"
  }
}

resource "aws_secretsmanager_secret_version" "db_credentials" {
  secret_id = aws_secretsmanager_secret.db_credentials.id
  secret_string = jsonencode({
    username = "admin"
    password = random_password.db_password.result
  })
}

# Generate secure random password
resource "random_password" "db_password" {
  length  = 32
  special = true
}

resource "random_id" "suffix" {
  byte_length = 4
}

# Secure EC2 instance
resource "aws_instance" "secure_ec2" {
  ami           = "ami-0c55b159cbfafe1f0" # Amazon Linux 2 (example AMI)
  instance_type = "t2.micro"

  # Good: Encrypted root volume
  root_block_device {
    volume_size = 20
    volume_type = "gp3" # gp3 is more cost-effective than gp2
    encrypted   = true
    kms_key_id  = var.kms_key_id != "" ? var.kms_key_id : null
  }

  # Good: Using secure security group
  vpc_security_group_ids = [aws_security_group.secure_sg.id]

  # Good: IMDSv2 enforced
  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required" # Enforce IMDSv2
    http_put_response_hop_limit = 1
    instance_metadata_tags      = "enabled"
  }

  # Good: Detailed monitoring enabled
  monitoring = true

  # Good: IAM instance profile attached
  iam_instance_profile = aws_iam_instance_profile.ec2_profile.name

  # Good: No hardcoded secrets, reference to Secrets Manager
  user_data = <<-EOF
              #!/bin/bash
              # Install AWS CLI and jq for secrets retrieval
              yum update -y
              yum install -y aws-cli jq httpd

              # Retrieve secrets from Secrets Manager
              SECRET_ARN="${aws_secretsmanager_secret.db_credentials.arn}"
              REGION="us-east-1"

              # Get secret value
              SECRET_JSON=$(aws secretsmanager get-secret-value --secret-id $SECRET_ARN --region $REGION --query SecretString --output text)

              # Parse and use secrets securely (example - not stored in files)
              export DB_USERNAME=$(echo $SECRET_JSON | jq -r '.username')
              export DB_PASSWORD=$(echo $SECRET_JSON | jq -r '.password')

              # Start services
              systemctl start httpd
              systemctl enable httpd
              EOF

  # Prevent accidental termination
  disable_api_termination = false # Set to true for production

  # Enable EBS optimization
  ebs_optimized = true

  tags = {
    Name        = "secure-web-server"
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}

# S3 bucket with full security configurations
resource "aws_s3_bucket" "secure_bucket" {
  bucket = "my-secure-bucket-${random_id.bucket_suffix.hex}"

  tags = {
    Name        = "secure-bucket"
    Environment = "production"
  }
}

# Good: Block all public access
resource "aws_s3_bucket_public_access_block" "secure_bucket_pab" {
  bucket = aws_s3_bucket.secure_bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Good: KMS encryption
resource "aws_kms_key" "s3_key" {
  description             = "KMS key for S3 bucket encryption"
  deletion_window_in_days = 10
  enable_key_rotation     = true

  tags = {
    Name = "s3-encryption-key"
  }
}

resource "aws_kms_alias" "s3_key_alias" {
  name          = "alias/s3-bucket-key"
  target_key_id = aws_kms_key.s3_key.key_id
}

resource "aws_s3_bucket_server_side_encryption_configuration" "secure_bucket_sse" {
  bucket = aws_s3_bucket.secure_bucket.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.s3_key.arn
    }
    bucket_key_enabled = true
  }
}

# Good: Versioning enabled
resource "aws_s3_bucket_versioning" "secure_bucket_versioning" {
  bucket = aws_s3_bucket.secure_bucket.id

  versioning_configuration {
    status = "Enabled"
  }
}

# Good: Logging enabled
resource "aws_s3_bucket" "log_bucket" {
  bucket = "my-secure-logs-${random_id.bucket_suffix.hex}"

  tags = {
    Name = "log-bucket"
  }
}

# Public access block for log bucket
resource "aws_s3_bucket_public_access_block" "log_bucket_pab" {
  bucket = aws_s3_bucket.log_bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# KMS key for log bucket
resource "aws_kms_key" "log_bucket_key" {
  description             = "KMS key for log bucket encryption"
  deletion_window_in_days = 10
  enable_key_rotation     = true

  tags = {
    Name = "log-bucket-encryption-key"
  }
}

resource "aws_kms_alias" "log_bucket_key_alias" {
  name          = "alias/log-bucket-key"
  target_key_id = aws_kms_key.log_bucket_key.key_id
}

# Server-side encryption for log bucket (using SSE-S3 as SSE-KMS not supported for logging destination)
resource "aws_s3_bucket_server_side_encryption_configuration" "log_bucket_sse" {
  bucket = aws_s3_bucket.log_bucket.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Versioning for log bucket
resource "aws_s3_bucket_versioning" "log_bucket_versioning" {
  bucket = aws_s3_bucket.log_bucket.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_logging" "secure_bucket_logging" {
  bucket = aws_s3_bucket.secure_bucket.id

  target_bucket = aws_s3_bucket.log_bucket.id
  target_prefix = "s3-access-logs/"
}

resource "random_id" "bucket_suffix" {
  byte_length = 4
}

# Outputs (sensitive values marked appropriately)
output "instance_id" {
  value       = aws_instance.secure_ec2.id
  description = "ID of the secure EC2 instance"
}

output "bucket_name" {
  value       = aws_s3_bucket.secure_bucket.id
  description = "Name of the secure S3 bucket"
}

# Don't output sensitive information like IPs in production
output "instance_private_ip" {
  value       = aws_instance.secure_ec2.private_ip
  description = "Private IP of the EC2 instance"
}
