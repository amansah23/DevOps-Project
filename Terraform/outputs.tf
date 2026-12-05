
output "app_instance_id" {
  description = "Application EC2 instance ID"
  value       = aws_instance.app_server.id
}

output "app_public_ip" {
  description = "Application server public IP"
  value       = aws_instance.app_server.public_ip
}

output "app_public_dns" {
  description = "Application server public DNS"
  value       = aws_instance.app_server.public_dns
}

output "monitor_instance_id" {
  description = "Monitoring EC2 instance ID"
  value       = aws_instance.monitor_server.id
}

output "monitor_public_ip" {
  description = "Monitoring server public IP"
  value       = aws_instance.monitor_server.public_ip
}

output "monitor_public_dns" {
  description = "Monitoring server public DNS"
  value       = aws_instance.monitor_server.public_dns
}

output "ssh_app_command" {
  description = "SSH command for application server"
  value       = "ssh -i ~/.ssh/clipvault-devops ubuntu@${aws_instance.app_server.public_ip}"
}

output "ssh_monitor_command" {
  description = "SSH command for monitoring server"
  value       = "ssh -i ~/.ssh/clipvault-devops ubuntu@${aws_instance.monitor_server.public_ip}"
}
