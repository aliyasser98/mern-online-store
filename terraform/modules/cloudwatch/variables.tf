variable "cluster_name" {
  description = "EKS cluster name for CloudWatch monitoring"
  type        = string
}

variable "instance_id" {
  description = "EC2 instance ID for CloudWatch monitoring"
  type        = string
}

variable "log_retention_days" {
  description = "CloudWatch log retention period in days"
  type        = number
}

variable "environment" {
  description = "Environment"
  type        = string
}
variable "region" {
  description = "AWS region"
  type        = string
}