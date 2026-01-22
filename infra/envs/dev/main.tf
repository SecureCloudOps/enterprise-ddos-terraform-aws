locals {
  tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

data "aws_s3_bucket" "state" {
  bucket = var.state_bucket_name
}

data "aws_dynamodb_table" "lock" {
  name = var.lock_table_name
}

data "terraform_remote_state" "bootstrap" {
  backend = "s3"

  config = {
    bucket = var.state_bucket_name
    key    = var.bootstrap_state_key
    region = var.region
  }
}

module "network" {
  source = "../../modules/network"

  vpc_cidr             = var.vpc_cidr
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  azs                  = var.azs
  tags                 = local.tags
}

module "logging" {
  source = "../../modules/logging"

  retention_days = var.log_retention_days
  tags           = local.tags
}

module "alb" {
  source = "../../modules/alb"

  vpc_id                        = module.network.vpc_id
  public_subnet_ids             = module.network.public_subnet_ids
  health_check_path             = "/"
  logs_bucket_name              = module.logging.logs_bucket_name
  logs_bucket_policy_depends_on = module.logging.logs_bucket_policy_id
  logs_prefix                   = "alb"
  tags                          = local.tags
}

module "ecs_fargate" {
  source = "../../modules/ecs_fargate"

  vpc_id             = module.network.vpc_id
  private_subnet_ids = module.network.private_subnet_ids
  alb_sg_id          = module.alb.alb_sg_id
  target_group_arn   = module.alb.target_group_arn
  listener_arn       = module.alb.listener_arn
  region             = var.region
  app_port           = 80
  desired_count      = 2
  tags               = local.tags
}

module "waf" {
  source = "../../modules/waf"

  environment       = var.environment
  rate_limit        = var.waf_rate_limit
  allowed_countries = var.waf_allowed_countries
  ip_allowlist      = var.ip_allowlist
  ip_denylist       = var.ip_denylist
  tags              = local.tags
}

module "cloudfront" {
  source = "../../modules/cloudfront"

  alb_dns_name     = module.alb.alb_dns_name
  waf_web_acl_id   = module.waf.cloudfront_web_acl_arn
  logs_bucket_name = module.logging.logs_bucket_name
  logs_prefix      = "cloudfront/"
  tags             = local.tags
}

resource "aws_wafv2_web_acl_association" "alb" {
  resource_arn = module.alb.alb_arn
  web_acl_arn  = module.waf.alb_web_acl_arn
}

module "iam_oidc" {
  source = "../../modules/iam_oidc"

  github_owner                = var.github_owner
  github_repo                 = var.github_repo
  state_bucket_arn            = data.terraform_remote_state.bootstrap.outputs.state_bucket_arn
  lock_table_arn              = data.terraform_remote_state.bootstrap.outputs.lock_table_arn
  logs_bucket_arn             = module.logging.logs_bucket_arn
  ecs_task_execution_role_arn = module.ecs_fargate.ecs_task_execution_role_arn
  tags                        = local.tags
}
