output "vpc_id" {
  description = "The ID of the VPC"
  value       = aws_vpc.amazona_vpc.id
  
}
output "public_subnet_ids" {
  description = "The IDs of the public subnets"
  value       = aws_subnet.amazona_public_subnet[*].id
}
output "private_subnet_ids" {
  description = "The IDs of the private subnets"
  value       = aws_subnet.amazona_private_subnet[*].id
}
output "security_group_id" {
  description = "The ID of the security group"
  value       = aws_security_group.amazona_sg.id
}