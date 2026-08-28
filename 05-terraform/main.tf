###############################################################################
# Terraform basics: S3 bucket (state/backup storage) + one EC2 web instance.
#
# Workflow:
#   terraform init      # download providers
#   terraform plan      # preview changes (READ THIS CAREFULLY)
#   terraform apply     # create for real
#   terraform destroy   # tear it all down (free tier hygiene!)
#
# Requires: AWS credentials configured (env vars or `aws configure`).
###############################################################################

terraform {
  required_version = ">= 1.6"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Remote state: keep state in S3 so it survives my laptop.
  # (Uncomment after creating the bucket once, to avoid a chicken-and-egg.)
  # backend "s3" {
  #   bucket = "azhar-terraform-state-bucket"
  #   key    = "devops-hands-on.tfstate"
  #   region = "ap-south-1"
  # }
}

provider "aws" {
  region = var.aws_region
}

# ---------------------------------------------------------------------------
# S3 bucket for backups / Terraform state
# ---------------------------------------------------------------------------
resource "aws_s3_bucket" "backups" {
  bucket = "${var.project_name}-backups-${data.aws_caller_identity.current.account_id}"

  tags = {
    Project = var.project_name
    Purpose = "backups"
    Managed = "terraform"     # convention: everything Terraform owns says so
  }
}

resource "aws_s3_bucket_versioning" "backups" {
  bucket = aws_s3_bucket.backups.id
  versioning_configuration {
    status = "Enabled"        # protect state files from my own mistakes
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "backups" {
  bucket = aws_s3_bucket.backups.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

data "aws_caller_identity" "current" {}

# ---------------------------------------------------------------------------
# EC2 instance running nginx
# ---------------------------------------------------------------------------
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]   # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}

resource "aws_instance" "web" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = var.instance_type      # t2.micro/t3.micro = free tier

  vpc_security_group_ids = [aws_security_group.web.id]

  # nginx installed on first boot by cloud-init (user data script)
  user_data = <<-EOF
              #!/bin/bash
              apt-get update
              apt-get install -y nginx
              systemctl enable --now nginx
              echo "<h1>Provisioned by Terraform</h1>" > /var/www/html/index.html
              EOF

  tags = {
    Name    = "${var.project_name}-web"
    Project = var.project_name
    Managed = "terraform"
  }
}

resource "aws_security_group" "web" {
  name        = "${var.project_name}-web-sg"
  description = "Allow HTTP + SSH for the Terraform practice instance"

  ingress {
    description = "HTTP from anywhere"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # In real life: restrict SSH to MY IP, or use SSM Session Manager instead.
  ingress {
    description = "SSH from my IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]   # TODO: lock this down
  }

  egress {
    description = "allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
