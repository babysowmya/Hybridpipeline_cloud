import boto3

# Create SQS client (IMPORTANT: use HTTPS)
sqs = boto3.client(
    'sqs',
    region_name='us-east-1',
    endpoint_url='https://localhost:4566',  # ✅ FIXED
    aws_access_key_id='test',
    aws_secret_access_key='test',
    verify=False  # ✅ required for LocalStack HTTPS
)

# Queue URL
queue_url = 'https://localhost:4566/000000000000/data-processing-queue'

# Send message
response = sqs.send_message(
    QueueUrl=queue_url,
    MessageBody='Hello Final Pipeline'
)

print("Message sent!")
print(response)