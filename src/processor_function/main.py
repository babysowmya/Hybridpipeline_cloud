import base64
import json
import boto3

dynamodb = boto3.resource(
    'dynamodb',
    endpoint_url="http://localhost:4566",
    region_name="us-east-1",
    aws_access_key_id="test",
    aws_secret_access_key="test"
)

table = dynamodb.Table("your-table-name")

def process_event(event, context):
    try:
        message = base64.b64decode(event['data']).decode('utf-8')
        print("Received:", message)

        data = {
            "id": str(hash(message)),
            "message": message
        }

        table.put_item(Item=data)

        print("Inserted into DynamoDB")

    except Exception as e:
        print("Error:", str(e))