provider "aws" {
  region = "ap-southeast-2"
}

# VPC
resource "aws_vpc" "trend" {
  cidr_block = "10.0.0.0/16"
  tags       = { Name = "trend-vpc" }
}

resource "aws_subnet" "public1" {
  vpc_id                  = aws_vpc.trend.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "ap-southeast-2a"
  map_public_ip_on_launch = true
  tags                    = { Name = "trend-public-1" }
}

resource "aws_subnet" "public2" {
  vpc_id                  = aws_vpc.trend.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "ap-southeast-2b"
  map_public_ip_on_launch = true
  tags                    = { Name = "trend-public-2" }
}

# Jenkins EC2 - Terraform la install
resource "aws_instance" "jenkins" {
  ami           = "ami-0a0e5d9c7c336a72b"
  instance_type = "t2.medium"
  subnet_id     = aws_subnet.public1.id
  user_data     = <<-EOT
    #!/bin/bash
    apt update -y
    apt install -y openjdk-17-jdk docker.io
    systemctl start jenkins
  EOT
  tags          = { Name = "jenkins-server" }
}

# EKS IAM Role
resource "aws_iam_role" "eks_role" {
  name = "trend-eks-role"
  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Principal = { Service = "eks.amazonaws.com" }, Action = "sts:AssumeRole" }]
  })
}

resource "aws_iam_role_policy_attachment" "eks_policy" {
  role       = aws_iam_role.eks_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}

# EKS Cluster
resource "aws_eks_cluster" "trend" {
  name     = "trend-cluster"
  version  = "1.30"
  role_arn = aws_iam_role.eks_role.arn
  vpc_config {
    subnet_ids = [aws_subnet.public1.id, aws_subnet.public2.id]
  }
  depends_on = [aws_iam_role_policy_attachment.eks_policy]
}
