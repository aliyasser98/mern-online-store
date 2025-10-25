variable "region" {
	description = "The AWS region to deploy resources."
	type        = string
}
variable "environment" {
	description = "The environment for the deployment (e.g., dev, prod)."
	type        = string
}
variable "vpc_cidr" {
	description = "The CIDR block for the VPC."
	type        = string
}

variable "subnet_count" {
	description = "Number of public and private subnets to create."
	type        = number
}

variable "cluster_name" {
	description = "The name of the EKS cluster."
	type        = string
}

variable "frontend_repository_name" {
	description = "The name of the frontend ECR repository."
	type        = string
}

variable "backend_repository_name" {
	description = "The name of the backend ECR repository."
	type        = string
}

variable "instance_type" {
	description = "EC2 instance type."
	type        = string
}

variable "ami_id" {
	description = "The AMI ID for the EC2 instances."
	type        = string
}

variable "log_retention_days" {
	description = "CloudWatch log retention period in days."
	type        = number
}

