output "repository_arn" {
  value = aws_ecr_repository.ecr_repository_roofradar.arn
}

output "repository_url" {
  value = aws_ecr_repository.ecr_repository_roofradar.repository_url
}
