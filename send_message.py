import boto3

# Connect to LocalStack SQS
sqs = boto3.client(
    "sqs",
    endpoint_url="http://localhost:4566",  # LocalStack SQS endpoint
    region_name="us-east-1",
    aws_access_key_id="test",
    aws_secret_access_key="test",
)

# SQS queue URL
QUEUE_URL = "http://localhost:4566/000000000000/my-queue"

# Send a test message
sqs.send_message(QueueUrl=QUEUE_URL, MessageBody="Hello from SQS!")

print("Message sent to SQS!")
