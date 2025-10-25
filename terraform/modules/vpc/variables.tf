variable "vpc_cidr" {
  description = "The CIDR block for the VPC"
  type        = string
  
  
}
variable "environment" {
  description = "The environment for the VPC (e.g., dev, prod)"
  type        = string
 
}
variable "region" {
  description = "The AWS region to deploy the VPC"
  type        = string
  
}
variable "subnet_count" {
  description = "Number of public and private subnets to create"
  type        = number

}
