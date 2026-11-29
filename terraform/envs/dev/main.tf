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