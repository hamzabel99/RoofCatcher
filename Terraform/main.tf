provider "aws" {
  region = "eu-west-3" 
}

module "my_s3_bucket" {
  source            = "./modules/static_front_s3_bucket"
  bucket_name       = "roofradar"
  versioning_enabled = true
  local_static_folder="../Front"
  tags = {
    Environment = "Dev"
    Projet      = "Demo S3"
  }
}

module "my_ecr_repository" {
  source   = "./modules/ecr_repository"
  name     = "roofradar_repo" 
  scan_on_push = "true"
  }

module "network" {
  source   = "./modules/network"
  subnet_ids = module.network.subnet_ids
  security_group_ids = module.network.security_group_ids
  }

module "dynamodb" {
  source   = "./modules/dynamodb"
  }

module "ecs_deployement" {
  source   = "./modules/ecs_api"
  repository_url =module.my_ecr_repository.repository_url
  subnet_ids = module.network.subnet_ids
  security_group_ids = module.network.security_group_ids
  target_group_arn = module.network.target_group_arn_arn
  arn_table_dynamo = module.dynamodb.arn_table_dynamo
  }

module "dns" {
  source   = "./modules/dns"
  }
