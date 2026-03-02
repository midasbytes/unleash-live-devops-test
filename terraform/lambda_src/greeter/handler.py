import json
import os
import uuid
from datetime import datetime

import boto3

dynamodb = boto3.resource("dynamodb")
sns = boto3.client("sns", region_name="us-east-1")

TABLE_NAME = os.environ["DYNAMODB_TABLE"]
SNS_TOPIC_ARN = os.environ["SNS_TOPIC_ARN"]
CANDIDATE_EMAIL = os.environ["CANDIDATE_EMAIL"]
GITHUB_REPO_URL = os.environ["GITHUB_REPO_URL"]
AWS_REGION_NAME = os.environ.get("AWS_REGION", "unknown")


def handler(event, context):
    request_id = str(uuid.uuid4())
    timestamp = datetime.utcnow().isoformat()

    # Write greeting log to DynamoDB
    table = dynamodb.Table(TABLE_NAME)
    table.put_item(
        Item={
            "RequestId": request_id,
            "Timestamp": timestamp,
            "Source": "Lambda",
            "Region": AWS_REGION_NAME,
            "Email": CANDIDATE_EMAIL,
        }
    )

    # Publish verification message to SNS
    sns_message = {
        "email": CANDIDATE_EMAIL,
        "source": "Lambda",
        "region": AWS_REGION_NAME,
        "repo": GITHUB_REPO_URL,
    }

    sns.publish(
        TopicArn=SNS_TOPIC_ARN,
        Message=json.dumps(sns_message),
        Subject=f"Lambda Greeting from {AWS_REGION_NAME}",
    )

    return {
        "statusCode": 200,
        "headers": {"Content-Type": "application/json"},
        "body": json.dumps(
            {
                "message": f"Hello from {AWS_REGION_NAME}!",
                "requestId": request_id,
                "timestamp": timestamp,
                "source": "Lambda",
                "region": AWS_REGION_NAME,
            }
        ),
    }
