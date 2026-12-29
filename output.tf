output "Instance_public_ip" {
  description = "public ip of the aws instance"
  value       = aws_instance.lab_1.public_ip
}
