variable "project_name" {
  description = "Name prefix for resources"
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

variable "greeter_invoke_arn" {
  description = "Greeter Lambda invoke ARN"
  type        = string
}

variable "greeter_function_name" {
  description = "Greeter Lambda function name"
  type        = string
}

variable "dispatcher_invoke_arn" {
  description = "Dispatcher Lambda invoke ARN"
  type        = string
}

variable "dispatcher_function_name" {
  description = "Dispatcher Lambda function name"
  type        = string
}
