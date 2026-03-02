import json
import os

import boto3

ecs = boto3.client("ecs")

CLUSTER_ARN = os.environ["ECS_CLUSTER_ARN"]
TASK_DEFINITION_ARN = os.environ["ECS_TASK_DEFINITION_ARN"]
SUBNET_IDS = os.environ["ECS_SUBNET_IDS"].split(",")
SECURITY_GROUP_ID = os.environ["ECS_SECURITY_GROUP_ID"]
AWS_REGION_NAME = os.environ.get("AWS_REGION", "unknown")


def handler(event, context):
    response = ecs.run_task(
        cluster=CLUSTER_ARN,
        taskDefinition=TASK_DEFINITION_ARN,
        launchType="FARGATE",
        count=1,
        networkConfiguration={
            "awsvpcConfiguration": {
                "subnets": SUBNET_IDS,
                "securityGroups": [SECURITY_GROUP_ID],
                "assignPublicIp": "ENABLED",
            }
        },
    )

    tasks = response.get("tasks", [])
    task_arns = [t["taskArn"] for t in tasks]

    return {
        "statusCode": 200,
        "headers": {"Content-Type": "application/json"},
        "body": json.dumps(
            {
                "message": f"ECS task dispatched in {AWS_REGION_NAME}",
                "taskArns": task_arns,
                "region": AWS_REGION_NAME,
            }
        ),
    }
