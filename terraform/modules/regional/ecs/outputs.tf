output "cluster_arn" {
  description = "ECS cluster ARN"
  value       = aws_ecs_cluster.main.arn
}

output "task_definition_arn" {
  description = "ECS task definition ARN"
  value       = aws_ecs_task_definition.sns_publisher.arn
}

output "subnet_ids" {
  description = "Subnet IDs for running tasks"
  value       = var.subnet_ids
}

output "security_group_id" {
  description = "Security group ID for running tasks"
  value       = var.security_group_id
}

output "task_role_arn" {
  description = "ECS task role ARN"
  value       = aws_iam_role.ecs_task.arn
}
