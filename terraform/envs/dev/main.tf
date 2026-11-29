provider "aws" {
  region  = var.region
  profile = var.profile

  default_tags {
    tags = {
      Project     = "glpi-aws-modernization"
      Environment = "dev"
      ManagedBy   = "terraform"
    }
  }
}

module "network" {
  source = "../../modules/network"
  name   = "glpi-dev"
}

module "ecr" {
  source       = "../../modules/ecr"
  name         = "glpi-modernization"
  force_delete = true
}

module "security" {
  source = "../../modules/security"
  name   = "glpi-dev"
  vpc_id = module.network.vpc_id
}

module "rds" {
  source             = "../../modules/rds"
  name               = "glpi-dev"
  subnet_ids         = module.network.private_subnet_ids
  security_group_ids = [module.security.db_sg_id]
}

module "alb" {
  source             = "../../modules/alb"
  name               = "glpi-dev"
  vpc_id             = module.network.vpc_id
  subnet_ids         = module.network.public_subnet_ids
  security_group_ids = [module.security.alb_sg_id]
}

module "ecs" {
  source                 = "../../modules/ecs"
  name                   = "glpi-dev"
  image                  = "${module.ecr.repository_url}:0.2.0-test"
  subnet_ids             = module.network.public_subnet_ids
  security_group_ids     = [module.security.ecs_sg_id]
  target_group_arn       = module.alb.target_group_arn
  db_host                = module.rds.address
  db_name                = module.rds.db_name
  db_secret_arn          = module.rds.master_secret_arn
  efs_file_system_id     = module.efs.file_system_id
  config_access_point_id = module.efs.config_access_point_id
  files_access_point_id  = module.efs.files_access_point_id
}

module "efs" {
  source             = "../../modules/efs"
  name               = "glpi-dev"
  subnet_ids         = module.network.public_subnet_ids
  security_group_ids = [module.security.efs_sg_id]
}