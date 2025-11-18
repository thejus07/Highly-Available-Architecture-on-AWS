terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
  required_version = ">= 1.0.0"
}

provider "aws" {
  region = var.region
}

resource "aws_vpc" "ha_vpc" {
  cidr_block = var.vpc_cidr
  tags = { Name = "ha-demo-vpc" }
}

resource "aws_subnet" "public_a" {
  vpc_id            = aws_vpc.ha_vpc.id
  cidr_block        = var.public_subnet_a_cidr
  availability_zone = data.aws_availability_zones.available.names[0]
  tags = { Name = "ha-public-a" }
}

resource "aws_subnet" "public_b" {
  vpc_id            = aws_vpc.ha_vpc.id
  cidr_block        = var.public_subnet_b_cidr
  availability_zone = data.aws_availability_zones.available.names[1]
  tags = { Name = "ha-public-b" }
}

data "aws_availability_zones" "available" {}

resource "aws_security_group" "web_sg" {
  name        = "ha-web-sg"
  description = "Allow HTTP/HTTPS"
  vpc_id      = aws_vpc.ha_vpc.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_launch_template" "web_lt" {
  name_prefix   = "ha-web-lt-"
  image_id      = data.aws_ami.amazon_linux.id
  instance_type = var.instance_type
  security_group_names = [aws_security_group.web_sg.name]

  user_data = base64encode("#!/bin/bash\nyum update -y\nyum install -y httpd\nsystemctl enable httpd\nsystemctl start httpd\necho 'Hello from HA demo' > /var/www/html/index.html")
}

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

resource "aws_autoscaling_group" "web_asg" {
  desired_capacity     = 2
  max_size             = 4
  min_size             = 2
  launch_template {
    id      = aws_launch_template.web_lt.id
    version = "$Latest"
  }
  vpc_zone_identifier = [aws_subnet.public_a.id, aws_subnet.public_b.id]
  tag {
    key                 = "Name"
    value               = "ha-demo-asg"
    propagate_at_launch = true
  }
  health_check_type = "EC2"
}

resource "aws_db_subnet_group" "db_subnet" {
  name       = "ha-db-subnet"
  subnet_ids = [aws_subnet.public_a.id, aws_subnet.public_b.id]
}

resource "aws_db_instance" "rds" {
  allocated_storage    = 20
  engine               = "mysql"
  instance_class       = "db.t3.micro"
  name                 = "demo_db"
  username             = "adminuser"
  password             = var.db_password
  db_subnet_group_name = aws_db_subnet_group.db_subnet.name
  multi_az             = true
  skip_final_snapshot  = true
}

output "alb_dns" {
  value = aws_autoscaling_group.web_asg.name
  description = "ASG name (replace with ALB in extended example)"
}
