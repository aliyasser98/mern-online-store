variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}
variable "ami_id" {
  description = "The AMI ID for the EC2 instances"
  type        = string
  
}
variable "public_subnet_ids" {
  description = "List of public subnet IDs for the EC2 instances"
  type        = list(string)
 
}
variable "environment" {
  description = "Environment"
  type= string

}
variable "security_group_id" {
  description = "The ID of the security group to associate with the EC2 instances"
  type        = string
}
