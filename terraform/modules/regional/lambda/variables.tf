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

variable "dynamodb_table_name" {
  description = "DynamoDB table name for greeting logs"
  type        = string
}

variable "dynamodb_table_arn" {
  description = "DynamoDB table ARN"
  type        = string
}

variable "ecs_cluster_arn" {
  description = "ECS cluster ARN for dispatcher"
  type        = string
}

variable "ecs_task_definition_arn" {
  description = "ECS task definition ARN for dispatcher"
  type        = string
}

variable "ecs_subnet_ids" {
  description = "Subnet IDs for ECS tasks"
  type        = list(string)
}

variable "ecs_security_group_id" {
  description = "Security group ID for ECS tasks"
  type        = string
}

variable "lambda_src_path" {
  description = "Path to the lambda source code directory"
  type        = string
}
