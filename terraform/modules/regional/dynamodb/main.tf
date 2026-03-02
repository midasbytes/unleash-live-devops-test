resource "aws_dynamodb_table" "greeting_logs" {
  name         = "${var.project_name}-GreetingLogs"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "RequestId"

  attribute {
    name = "RequestId"
    type = "S"
  }

  tags = {
    Name = "${var.project_name}-GreetingLogs"
  }
}
