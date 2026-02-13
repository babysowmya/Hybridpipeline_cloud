import os
import boto3
from botocore.exceptions import ClientError

LOCALSTACK_ENDPOINT = os.getenv("LOCALSTACK_ENDPOINT", "http://localhost:4566")

sqs = boto3.client(
    "sqs",
    endpoint_url=LOCALSTACK_ENDPOINT,
    region_name="us-east-1",
    aws_access_key_id="test",
    aws_secret_access_key="test",
)

QUEUE_NAME = "my-queue"

# Create queue if it doesn't exist
try:
    response = sqs.create_queue(QueueName=QUEUE_NAME)
    QUEUE_URL = response['QueueUrl']
    print(f"Queue ready at {QUEUE_URL}")
except ClientError as e:
    print("Error creating queue:", e)
    exit(1)

# Receive messages
response = sqs.receive_message(
    QueueUrl=QUEUE_URL,
    MaxNumberOfMessages=1,
    WaitTimeSeconds=5
)

print(response)
