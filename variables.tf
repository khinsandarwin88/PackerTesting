variable "vpc_id" {
  type        = string
  description = "Default VPC ID in eu-west-1"
  default     = "vpc-0162db17244502742"
}

variable "instance_type" {
  type        = string
  description = "EC2 instance type for running fake-service"
  default     = "t3.micro"
}

variable "customer_ami_id" {
  type        = string
  description = "AMI ID built for customer service"
  default     = "ami-0ead0dd23eacfc118"
}

variable "account_ami_id" {
  type        = string
  description = "AMI ID built for account service"
  default     = "ami-02578974ee5ed8c6b"
}

variable "statement_ami_id" {
  type        = string
  description = "AMI ID built for statement service"
  default     = "ami-05a1307490bc0cec5"
}