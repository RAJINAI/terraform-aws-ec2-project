# Default VPC
data "aws_vpc" "default" {       #vpc= virtul private cloud
  default = true
}

# Default Subnet (pick first one)    
data "aws_subnets" "default" {  
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}
 #subnets are IP's virtual groups 
 #publi subnets: accesess / private subnets: internl service communication

# Latest Amazon Linux 2023 AMI
data "aws_ami" "amazon_linux" { 
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }
} 

# Security Group
resource "aws_security_group" "web_sg_prakriti" {
  name        = "web-sg-prakriti"
  description = "Allow HTTP and SSH"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["43.245.85.164/32"]  #cidr_blocks = ["YOUR_IP/32"] You can your ip through this command "curl -4 ifconfig.me"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
# EC2 Instance 
resource "aws_instance" "ec2" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type         = var.instance_type
  subnet_id             = data.aws_subnets.default.ids[0]
  vpc_security_group_ids = [aws_security_group.web_sg_prakriti.id]
  associate_public_ip_address = true
  key_name = "prakriti-ec2-key"
  tags = {
    Name = var.instance_name
  }
}