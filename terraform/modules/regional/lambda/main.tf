data "aws_region" "current" {}

# --- Greeter Lambda ---

data "archive_file" "greeter" {
  type        = "zip"
  source_file = "${var.lambda_src_path}/greeter/handler.py"
  output_path = "${var.lambda_src_path}/.build/greeter-${data.aws_region.current.name}.zip"
}

resource "aws_iam_role" "greeter" {
  name = "${var.project_name}-greeter-${data.aws_region.current.name}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "lambda.amazonaws.com"
      }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "greeter_basic" {
  role       = aws_iam_role.greeter.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy" "greeter_app" {
  name = "greeter-permissions"
  role = aws_iam_role.greeter.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["dynamodb:PutItem"]
        Resource = var.dynamodb_table_arn
      },
      {
        Effect   = "Allow"
        Action   = ["sns:Publish"]
        Resource = var.sns_topic_arn
      }
    ]
  })
}

resource "aws_lambda_function" "greeter" {
  function_name    = "${var.project_name}-greeter"
  role             = aws_iam_role.greeter.arn
  handler          = "handler.handler"
  runtime          = "python3.12"
  timeout          = 30
  filename         = data.archive_file.greeter.output_path
  source_code_hash = data.archive_file.greeter.output_base64sha256

  environment {
    variables = {
      DYNAMODB_TABLE  = var.dynamodb_table_name
      SNS_TOPIC_ARN   = var.sns_topic_arn
      CANDIDATE_EMAIL = var.candidate_email
      GITHUB_REPO_URL = var.github_repo_url
    }
  }
}

# --- Dispatcher Lambda ---

data "archive_file" "dispatcher" {
  type        = "zip"
  source_file = "${var.lambda_src_path}/dispatcher/handler.py"
  output_path = "${var.lambda_src_path}/.build/dispatcher-${data.aws_region.current.name}.zip"
}

resource "aws_iam_role" "dispatcher" {
  name = "${var.project_name}-dispatcher-${data.aws_region.current.name}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "lambda.amazonaws.com"
      }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "dispatcher_basic" {
  role       = aws_iam_role.dispatcher.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy" "dispatcher_app" {
  name = "dispatcher-permissions"
  role = aws_iam_role.dispatcher.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ecs:RunTask"
        ]
        Resource = var.ecs_task_definition_arn
      },
      {
        Effect = "Allow"
        Action = [
          "iam:PassRole"
        ]
        Resource = "*"
        Condition = {
          StringLike = {
            "iam:PassedToService" = "ecs-tasks.amazonaws.com"
          }
        }
      }
    ]
  })
}

resource "aws_lambda_function" "dispatcher" {
  function_name    = "${var.project_name}-dispatcher"
  role             = aws_iam_role.dispatcher.arn
  handler          = "handler.handler"
  runtime          = "python3.12"
  timeout          = 30
  filename         = data.archive_file.dispatcher.output_path
  source_code_hash = data.archive_file.dispatcher.output_base64sha256

  environment {
    variables = {
      ECS_CLUSTER_ARN         = var.ecs_cluster_arn
      ECS_TASK_DEFINITION_ARN = var.ecs_task_definition_arn
      ECS_SUBNET_IDS          = join(",", var.ecs_subnet_ids)
      ECS_SECURITY_GROUP_ID   = var.ecs_security_group_id
    }
  }
}
