
# -----------------------------------------
# 1. Find default VPC
# -----------------------------------------

data "aws_vpc" "default" {
  default = true
}

# -----------------------------------------
# 2. Find subnets in default VPC
# -----------------------------------------

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

# -----------------------------------------
# 3. Find latest Ubuntu 24.04 AMI
# -----------------------------------------

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }
}

# -----------------------------------------
# 4. Create SSH Key Pair
# -----------------------------------------

resource "aws_key_pair" "clipvault_key" {
  key_name   = "${var.project_name}-key"
  public_key = file(var.public_key_path)

  tags = {
    Name = "${var.project_name}-key"
  }
}

# -----------------------------------------
# 5. Application Security Group
# -----------------------------------------

resource "aws_security_group" "app_sg" {
  name        = "${var.project_name}-app-sg"
  description = "Firewall for ClipVault application"
  vpc_id      = data.aws_vpc.default.id

  # SSH from your IP
  ingress {
    description = "SSH from my IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }

  # Public HTTP - future Nginx reverse proxy
  ingress {
    description = "Public HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # SSH from monitoring server for Ansible
  ingress {
    description     = "SSH from monitoring server"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.monitor_sg.id]
  }

  # Node.js health check - monitoring server only
  ingress {
    description     = "Node.js monitoring from Nagios server"
    from_port       = 3000
    to_port         = 3000
    protocol        = "tcp"
    security_groups = [aws_security_group.monitor_sg.id]
  }

  # Outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-app-sg"
  }
}

# -----------------------------------------
# 6. Monitoring Security Group
# -----------------------------------------

resource "aws_security_group" "monitor_sg" {
  name        = "${var.project_name}-monitor-sg"
  description = "Firewall for Nagios monitoring server"
  vpc_id      = data.aws_vpc.default.id

  # SSH access from your IP
  ingress {
    description = "SSH from my IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }

  # Nagios dashboard access from your IP
  ingress {
    description = "Nagios dashboard from my IP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }

  # Outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-monitor-sg"
  }
}

# -----------------------------------------
# 7. Application EC2 Instance
# -----------------------------------------

resource "aws_instance" "app_server" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.app_instance_type
  key_name                    = aws_key_pair.clipvault_key.key_name
  subnet_id                   = data.aws_subnets.default.ids[0]
  vpc_security_group_ids      = [aws_security_group.app_sg.id]
  associate_public_ip_address = true

  root_block_device {
    volume_size = 12
    volume_type = "gp3"
    encrypted   = true
  }

  tags = {
    Name    = "ClipVault-App"
    Project = var.project_name
    Role    = "Application"
  }
}

# -----------------------------------------
# 8. Monitoring EC2 Instance
# -----------------------------------------

resource "aws_instance" "monitor_server" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.monitor_instance_type
  key_name                    = aws_key_pair.clipvault_key.key_name
  subnet_id                   = data.aws_subnets.default.ids[0]
  vpc_security_group_ids      = [aws_security_group.monitor_sg.id]
  associate_public_ip_address = true

  root_block_device {
    volume_size = 15
    volume_type = "gp3"
    encrypted   = true
  }

  tags = {
    Name    = "ClipVault-Monitor"
    Project = var.project_name
    Role    = "Monitoring"
  }
}
