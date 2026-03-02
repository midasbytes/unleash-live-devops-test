# Unleash Live - AWS DevOps Assessment

Multi-region AWS infrastructure provisioned with Terraform, featuring authentication (Cognito), compute (Lambda + ECS Fargate), data (DynamoDB), and API Gateway across two regions.

## Architecture

```
                         ┌─────────────┐
                         │   Cognito    │
                         │ (us-east-1)  │
                         └──────┬───────┘
                                │ JWT
              ┌─────────────────┼─────────────────┐
              ▼                                    ▼
     ┌─────────────────┐                 ┌─────────────────┐
     │   us-east-1     │                 │   eu-west-1     │
     │                 │                 │                 │
     │  API Gateway    │                 │  API Gateway    │
     │  ├─ /greet      │                 │  ├─ /greet      │
     │  └─ /dispatch   │                 │  └─ /dispatch   │
     │                 │                 │                 │
     │  Lambda         │                 │  Lambda         │
     │  ├─ Greeter     │                 │  ├─ Greeter     │
     │  └─ Dispatcher  │                 │  └─ Dispatcher  │
     │                 │                 │                 │
     │  ECS Fargate    │                 │  ECS Fargate    │
     │  DynamoDB       │                 │  DynamoDB       │
     └────────┬────────┘                 └────────┬────────┘
              │                                    │
              └──────────► SNS Topic ◄─────────────┘
                        (us-east-1)
```

## Components

| Component | Purpose |
|-----------|---------|
| **Cognito** | User authentication (us-east-1 only). JWT tokens used by both regions. |
| **API Gateway** | HTTP API (v2) with JWT authorizer. Routes: `POST /greet`, `POST /dispatch` |
| **Lambda - Greeter** | Logs to DynamoDB, publishes verification to SNS |
| **Lambda - Dispatcher** | Launches ECS Fargate task |
| **ECS Fargate** | Runs `amazon/aws-cli` container to publish verification to SNS |
| **DynamoDB** | `GreetingLogs` table per region (PAY_PER_REQUEST) |

## Prerequisites

- AWS CLI configured with appropriate credentials
- Terraform >= 1.5.0
- Python 3.10+ (for tests)

## Deployment

```bash
cd terraform

# Initialize
terraform init

# Review
terraform plan

# Deploy
terraform apply
```

## Testing

After deployment, set the required environment variables from Terraform outputs:

```bash
export COGNITO_USER_POOL_ID=$(terraform -chdir=terraform output -raw cognito_user_pool_id)
export COGNITO_CLIENT_ID=$(terraform -chdir=terraform output -raw cognito_client_id)
export US_EAST_1_API_URL=$(terraform -chdir=terraform output -raw us_east_1_api_endpoint)
export EU_WEST_1_API_URL=$(terraform -chdir=terraform output -raw eu_west_1_api_endpoint)
export TEST_USERNAME=$(terraform -chdir=terraform output -raw cognito_test_username)
export TEST_PASSWORD=$(terraform -chdir=terraform output -raw cognito_test_password)

cd tests
pip install -r requirements.txt
python test_api.py
```

## Cleanup

```bash
cd terraform
terraform destroy
```

## CI/CD

The GitHub Actions pipeline (`.github/workflows/deploy.yml`) runs:

1. **Lint** - `terraform fmt -check` and `terraform validate`
2. **Security** - tfsec and Checkov scans
3. **Plan** - on pull requests
4. **Apply + Test** - on push to main

Required GitHub Secrets: `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, and test configuration variables.

## Candidate

- **Email**: peteraddo009@gmail.com
- **GitHub**: [midasbytes](https://github.com/midasbytes)
- **Repository**: https://github.com/midasbytes/aws-assessment
