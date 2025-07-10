output "subnet_ids" {
  description = "Liste des IDs des subnets publics"
  value       = [aws_subnet.public_subnet_1.id, aws_subnet.public_subnet_2.id]
}

output "security_group_ids" {
  description = "Liste des IDs des Security Groups"
  value       = [aws_security_group.ecs_sg.id]
}

output "target_group_arn" {
  description = "ARN du Target Group de l'ALB"
  value       = aws_lb_target_group.my_target_group.arn
}

output "my_alb_arn" {
  description = "ARN of the ALB"
  value = aws_lb.my_alb.arn
  
}
