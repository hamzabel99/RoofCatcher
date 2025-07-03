output "subnet_ids" {
  value = data.aws_subnets.default_public_subnets.ids
}


output "security_group_ids" {
  description = "Liste des IDs des Security Groups"
  value       = [aws_security_group.ecs_sg.id]
}

output "target_group_arn_arn" {
  description = "ARN de l'alb"
  value = aws_lb_target_group.my_target_group.arn
}
