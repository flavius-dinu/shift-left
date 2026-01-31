# Vulnerable Terraform Configuration for EC2 Instance
# This configuration intentionally contains security vulnerabilities for demonstration purposes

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

# Vulnerability 1: Security group with overly permissive rules
resource "aws_security_group" "vulnerable_sg" {
  name        = "vulnerable-web-sg"
  description = "Intentionally vulnerable security group"

  # Bad: SSH open to the world
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "SSH from anywhere"
  }

  # Bad: RDP open to the world
  ingress {
    from_port   = 3389
    to_port     = 3389
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "RDP from anywhere"
  }

  # Bad: All traffic allowed outbound (often unnecessary)
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "vulnerable-sg"
  }
}

# Vulnerability 2: EC2 instance with multiple security issues
resource "aws_instance" "vulnerable_ec2" {
  ami           = "ami-0c55b159cbfafe1f0" # Amazon Linux 2 (example AMI)
  instance_type = "t2.micro"

  # Bad: No encryption for root volume
  root_block_device {
    volume_size = 20
    volume_type = "gp2"
    encrypted   = false # Should be true
  }

  # Bad: Using the vulnerable security group
  vpc_security_group_ids = [aws_security_group.vulnerable_sg.id]

  # Bad: IMDSv1 enabled (should use IMDSv2 only)
  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "optional" # Should be "required" for IMDSv2
  }

  # Bad: No detailed monitoring
  monitoring = false

  # Bad: User data contains sensitive information
  user_data = <<-EOF
              #!/bin/bash
              export DB_PASSWORD="SuperSecret123!" # Hardcoded secret!
              export API_KEY="sk-1234567890abcdef"
              echo "DB_PASSWORD=$DB_PASSWORD" >> /etc/environment
              yum update -y
              yum install -y httpd
              systemctl start httpd
              systemctl enable httpd
              EOF

  tags = {
    Name        = "vulnerable-web-server"
    Environment = "dev"
  }
}

# Vulnerability 3: S3 bucket with public access and no encryption
resource "aws_s3_bucket" "vulnerable_bucket" {
  bucket = "my-vulnerable-bucket-${random_id.bucket_suffix.hex}"

  tags = {
    Name        = "vulnerable-bucket"
    Environment = "dev"
  }
}

# Bad: Public ACL
resource "aws_s3_bucket_public_access_block" "vulnerable_bucket_pab" {
  bucket = aws_s3_bucket.vulnerable_bucket.id

  block_public_acls       = false # Should be true
  block_public_policy     = false # Should be true
  ignore_public_acls      = false # Should be true
  restrict_public_buckets = false # Should be true
}

# Bad: No server-side encryption
resource "aws_s3_bucket_server_side_encryption_configuration" "vulnerable_bucket_sse" {
  bucket = aws_s3_bucket.vulnerable_bucket.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256" # Better to use aws:kms, but not configured
    }
  }
}

# Bad: Versioning not enabled
# (Missing resource for versioning)

# Bad: No logging enabled
# (Missing resource for logging)

resource "random_id" "bucket_suffix" {
  byte_length = 4
}

# Output sensitive information (bad practice)
output "instance_public_ip" {
  value       = aws_instance.vulnerable_ec2.public_ip
  description = "Public IP of the vulnerable EC2 instance"
}

output "bucket_name" {
  value = aws_s3_bucket.vulnerable_bucket.id
}
