variable "repository_url" {
    description = "Url du repository ecr"
    type=string
    default=""
}

variable "arn_table_dynamo_final_users"{
  type=string
  description = "ARN de la table dynamo des users finaux"

}

variable "arn_table_dynamo_pending_users"{
  type=string
  description = "ARN de la table dynamo des users en attente de confirmation"

}


variable "subnet_ids" {
  type = list(string)
  description = "Liste des IDs des subnets pour le service ECS"
}

variable "security_group_ids" {
  type = list(string)
  description = "Liste des IDs des security groups à associer"
}

variable "target_group_arn" {
  type = string
  description = "ARN du target group pour l'alb"
}
