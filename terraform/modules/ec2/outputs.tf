output "ec2_public_ip" {
  description = "Public IP address of EC2 instance"
  value = aws_instance.ec2_instance.public_ip
}
output "instance_id" {
  description = "The ID of the EC2 instance"
  value       = aws_instance.ec2_instance.id
}
output "ec2_role_arn" {
  description = "The ARN of the EC2 instance role"
  value       = aws_iam_role.ec2_role.arn
  
}
output "private_key_path" {
  description = "Path to the private key file for SSH access"
  value       = local_file.private_key.filename
  
}