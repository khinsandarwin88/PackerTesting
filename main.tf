resource "aws_security_group" "fake_service_sg" {
  name        = "sandar-fakeservice-sg"
  description = "Allow SSH and fake-service ports 9001-9003"
  vpc_id      = var.vpc_id

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Fake service ports"
    from_port   = 9001
    to_port     = 9003
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "sandar-fakeservice-sg"
  }
}

resource "aws_instance" "statement" {
  ami                    = var.statement_ami_id
  instance_type          = var.instance_type
  vpc_security_group_ids = [aws_security_group.fake_service_sg.id]

  tags = {
    Name    = "sandar-statement-ec2"
    Service = "statement"
  }
}

resource "aws_instance" "account" {
  ami                    = var.account_ami_id
  instance_type          = var.instance_type
  vpc_security_group_ids = [aws_security_group.fake_service_sg.id]
  depends_on             = [aws_instance.statement]

  user_data = <<-EOF
    #!/bin/bash
    set -e
    docker rm -f svc-account || true
    docker run -d --name svc-account --restart always \
      -p 9002:9002 \
      -e NAME=account \
      -e LISTEN_ADDR=0.0.0.0:9002 \
      -e "UPSTREAM_URIS=http://${aws_instance.statement.private_ip}:9003" \
      nicholasjackson/fake-service:v0.23.1
  EOF

  tags = {
    Name    = "sandar-account-ec2"
    Service = "account"
  }
}

resource "aws_instance" "customer" {
  ami                    = var.customer_ami_id
  instance_type          = var.instance_type
  vpc_security_group_ids = [aws_security_group.fake_service_sg.id]
  depends_on             = [aws_instance.account]

  user_data = <<-EOF
    #!/bin/bash
    set -e
    docker rm -f svc-customer || true
    docker run -d --name svc-customer --restart always \
      -p 9001:9001 \
      -e NAME=customer \
      -e LISTEN_ADDR=0.0.0.0:9001 \
      -e "UPSTREAM_URIS=http://${aws_instance.account.private_ip}:9002" \
      nicholasjackson/fake-service:v0.23.1
  EOF

  tags = {
    Name    = "sandar-customer-ec2"
    Service = "customer"
  }
}

output "customer_public_ip" {
  value = aws_instance.customer.public_ip
}

output "account_private_ip" {
  value = aws_instance.account.private_ip
}

output "statement_private_ip" {
  value = aws_instance.statement.private_ip
}