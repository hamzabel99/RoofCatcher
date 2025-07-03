resource "aws_ecr_repository" "ecr_repository_roofradar" {
  name                 = var.name
  image_scanning_configuration {
    scan_on_push = var.scan_on_push
  }
}