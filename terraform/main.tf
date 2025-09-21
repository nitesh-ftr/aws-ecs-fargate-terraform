# log_group
resource "aws_cloudwatch_log_group" "logs_group" {
  name = var.logs_group
}

# Setup network
module "network" {
  source = "./modules/network-setup"
 app     = var.app
}

# ecs with fargate only (single task definition + service discovery)
 module "ecs-farga" {
  depends_on          = [module.network]
  source              = "./modules/ecs-fargate"
  logs_group          = aws_cloudwatch_log_group.logs_group.name
  region              = var.region
  public_subnets_ids  = module.network.public_subnets_ids
  vpc_id              = module.network.vpc_id
  private_subnets_ids = [module.network.private_subnets_ids[0], module.network.private_subnets_ids[1]]
  app                 = var.app
  image               = var.image
 }