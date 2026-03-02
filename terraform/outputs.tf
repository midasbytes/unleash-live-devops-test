output "cognito_user_pool_id" {
  description = "Cognito User Pool ID"
  value       = module.cognito.user_pool_id
}

output "cognito_client_id" {
  description = "Cognito User Pool Client ID"
  value       = module.cognito.client_id
}

output "cognito_test_username" {
  description = "Test user username"
  value       = module.cognito.test_username
}

output "cognito_test_password" {
  description = "Test user password"
  value       = module.cognito.test_password
  sensitive   = true
}

output "us_east_1_api_endpoint" {
  description = "API Gateway endpoint in us-east-1"
  value       = module.us_east_1.api_endpoint
}

output "eu_west_1_api_endpoint" {
  description = "API Gateway endpoint in eu-west-1"
  value       = module.eu_west_1.api_endpoint
}
