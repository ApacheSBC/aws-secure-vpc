output "vpc_id" {
  description = "ID of the created VPC"
  value       = aws_vpc.main.id
}

output "instance_public_ip" {
  description = "Public IP address of the EC2 instance"
  value       = aws_instance.web.public_ip
}

output "instance_public_dns" {
  description = "Public DNS name of the EC2 instance"
  value       = aws_instance.web.public_dns
}

output "ssh_command" {
  description = "Ready-to-use SSH command (replace key path with your PEM file)"
  value       = "ssh -i ~/.ssh/your-key.pem ec2-user@${aws_instance.web.public_ip}"
}
