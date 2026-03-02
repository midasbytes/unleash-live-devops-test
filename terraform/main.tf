module "cognito" {
  source = "./modules/cognito"

  providers = {
    aws = aws.us_east_1
  }

  project_name    = var.project_name
  candidate_email = var.candidate_email
}

module "us_east_1" {
  source = "./modules/regional"

  providers = {
    aws = aws.us_east_1
  }

  project_name               = var.project_name
  sns_topic_arn              = var.sns_topic_arn
  candidate_email            = var.candidate_email
  github_repo_url            = var.github_repo_url
  cognito_user_pool_endpoint = module.cognito.user_pool_endpoint
  cognito_client_id          = module.cognito.client_id
  lambda_src_path            = "${path.module}/lambda_src"
}

module "eu_west_1" {
  source = "./modules/regional"

  providers = {
    aws = aws.eu_west_1
  }

  project_name               = var.project_name
  sns_topic_arn              = var.sns_topic_arn
  candidate_email            = var.candidate_email
  github_repo_url            = var.github_repo_url
  cognito_user_pool_endpoint = module.cognito.user_pool_endpoint
  cognito_client_id          = module.cognito.client_id
  lambda_src_path            = "${path.module}/lambda_src"
}
