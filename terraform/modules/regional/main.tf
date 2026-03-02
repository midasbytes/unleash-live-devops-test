module "vpc" {
  source       = "./vpc"
  project_name = var.project_name
}

module "dynamodb" {
  source       = "./dynamodb"
  project_name = var.project_name
}

module "ecs" {
  source            = "./ecs"
  project_name      = var.project_name
  sns_topic_arn     = var.sns_topic_arn
  candidate_email   = var.candidate_email
  github_repo_url   = var.github_repo_url
  subnet_ids        = module.vpc.public_subnet_ids
  security_group_id = module.vpc.ecs_security_group_id
}

module "lambda" {
  source                  = "./lambda"
  project_name            = var.project_name
  sns_topic_arn           = var.sns_topic_arn
  candidate_email         = var.candidate_email
  github_repo_url         = var.github_repo_url
  dynamodb_table_name     = module.dynamodb.table_name
  dynamodb_table_arn      = module.dynamodb.table_arn
  ecs_cluster_arn         = module.ecs.cluster_arn
  ecs_task_definition_arn = module.ecs.task_definition_arn
  ecs_subnet_ids          = module.vpc.public_subnet_ids
  ecs_security_group_id   = module.vpc.ecs_security_group_id
  lambda_src_path         = var.lambda_src_path
}

module "api_gateway" {
  source                     = "./api_gateway"
  project_name               = var.project_name
  cognito_user_pool_endpoint = var.cognito_user_pool_endpoint
  cognito_client_id          = var.cognito_client_id
  greeter_invoke_arn         = module.lambda.greeter_invoke_arn
  greeter_function_name      = module.lambda.greeter_function_name
  dispatcher_invoke_arn      = module.lambda.dispatcher_invoke_arn
  dispatcher_function_name   = module.lambda.dispatcher_function_name
}
