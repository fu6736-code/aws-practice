
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Project = var.project
      Env     = var.env
    }
  }
}

module "network" {
  source = "../../modules/network"

  env                = var.env
  region             = var.region
  vpc_cidr           = var.vpc_cidr
  subnets            = var.subnets
  enable_nat_gateway = var.enable_nat_gateway
  enable_s3_endpoint = var.enable_s3_endpoint
}

module "security" {
  source = "../../modules/security"

  env        = var.env
  vpc_id     = module.network.vpc_id
  subnet_ids = module.network.subnet_ids

  alb_port = var.alb_port
  app_port = var.app_port
  db_port  = var.db_port
}

output "vpc_id" {
  value = module.network.vpc_id
}

output "subnet_ids" {
  value = module.network.subnet_ids
}

output "security_group_ids" {
  value = module.security.security_group_ids
}
