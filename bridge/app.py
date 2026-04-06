import boto3
import time
from google.cloud import pubsub_v1

# AWS SQS (LocalStack)
sqs = boto3.client(
    "sqs",
    endpoint_url="http://localhost:4566",
    region_name="us-east-1",
    aws_access_key_id="test",
    aws_secret_access_key="test"
)

QUEUE_URL = "http://localhost:4566/000000000000/my-queue"

# GCP PubSub
publisher = pubsub_v1.PublisherClient()
topic_path = publisher.topic_path("hybrid-cloud-pipeline-487314", "localstack-events")

print("✅ Bridge started...")

while True:
    try:
        response = sqs.receive_message(
            QueueUrl=QUEUE_URL,
            MaxNumberOfMessages=1,
            WaitTimeSeconds=5
        )

        messages = response.get("Messages", [])

        if messages:
            for msg in messages:
                body = msg["Body"]
                print("📥 Received from SQS:", body)

                # Publish to Pub/Sub
                future = publisher.publish(topic_path, body.encode("utf-8"))
                future.result()
                print("📤 Sent to Pub/Sub")

                # Delete message
                sqs.delete_message(
                    QueueUrl=QUEUE_URL,
                    ReceiptHandle=msg["ReceiptHandle"]
                )
                print("🗑 Deleted from SQS")

        else:
            print("⏳ No messages...")
            time.sleep(2)

    except Exception as e:
        print("❌ Error:", e)
        time.sleep(5)