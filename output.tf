output "Instance_public_ip" {
  description = "public ip of the aws instance"
  value       = aws_instance.main.public_ip
}
