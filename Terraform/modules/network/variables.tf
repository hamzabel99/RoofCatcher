variable "subnet_ids" {
  type = list(string)
  description = "Liste des IDs des subnets pour le service ECS"
}

variable "security_group_ids" {
  type = list(string)
  description = "Liste des IDs des security groups à associer"
}