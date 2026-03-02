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

variable "subnet_ids" {
  description = "Subnet IDs for Fargate tasks"
  type        = list(string)
}

variable "security_group_id" {
  description = "Security group ID for Fargate tasks"
  type        = string
}
