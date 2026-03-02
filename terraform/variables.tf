variable "project_name" {
  description = "Name prefix for all resources"
  type        = string
  default     = "unleash-assessment"
}

variable "candidate_email" {
  description = "Candidate email for SNS verification"
  type        = string
  default     = "peteraddo009@gmail.com"
}

variable "sns_topic_arn" {
  description = "ARN of the Unleash Live candidate verification SNS topic"
  type        = string
  default     = "arn:aws:sns:us-east-1:637226132752:Candidate-Verification-Topic"
}

variable "github_repo_url" {
  description = "GitHub repository URL for SNS payloads"
  type        = string
  default     = "https://github.com/midasbytes/aws-assessment"
}
