variable "project_name" {
  description = "Name prefix for resources"
  type        = string
}

variable "sns_topic_arn" {
  description = "ARN of the SNS topic for verification"
  type        = string
}

variable "candidate_email" {
  description = "Candidate email for SNS payload"
  type        = string
}

variable "github_repo_url" {
  description = "GitHub repo URL for SNS payload"
  type        = string
}

variable "cognito_user_pool_endpoint" {
  description = "Cognito User Pool endpoint URL for JWT authorizer"
  type        = string
}

variable "cognito_client_id" {
  description = "Cognito User Pool Client ID for JWT audience"
  type        = string
}

variable "lambda_src_path" {
  description = "Path to the lambda source code directory"
  type        = string
}
