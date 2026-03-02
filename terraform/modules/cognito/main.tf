data "aws_region" "current" {}

resource "aws_cognito_user_pool" "main" {
  name = "${var.project_name}-user-pool"

  password_policy {
    minimum_length    = 8
    require_lowercase = true
    require_numbers   = true
    require_symbols   = false
    require_uppercase = true
  }

  auto_verified_attributes = ["email"]

  schema {
    name                = "email"
    attribute_data_type = "String"
    required            = true
    mutable             = true

    string_attribute_constraints {
      min_length = 1
      max_length = 256
    }
  }
}

resource "aws_cognito_user_pool_client" "main" {
  name         = "${var.project_name}-client"
  user_pool_id = aws_cognito_user_pool.main.id

  generate_secret = false

  explicit_auth_flows = [
    "ALLOW_USER_PASSWORD_AUTH",
    "ALLOW_REFRESH_TOKEN_AUTH",
  ]
}

resource "aws_cognito_user" "test_user" {
  user_pool_id = aws_cognito_user_pool.main.id
  username     = var.candidate_email

  attributes = {
    email          = var.candidate_email
    email_verified = "true"
  }

  temporary_password = "TempPass1!"
}

resource "null_resource" "set_permanent_password" {
  depends_on = [aws_cognito_user.test_user]

  provisioner "local-exec" {
    interpreter = ["PowerShell", "-Command"]
    command     = "& 'C:\\Program Files\\Amazon\\AWSCLIV2\\aws.exe' cognito-idp admin-set-user-password --user-pool-id ${aws_cognito_user_pool.main.id} --username ${var.candidate_email} --password 'Assessment2024!' --permanent --region ${data.aws_region.current.name}"
  }
}
