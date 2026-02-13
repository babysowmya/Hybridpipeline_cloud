# Hybrid Cloud Pipeline

## Overview
This project implements a hybrid cloud pipeline that integrates **LocalStack (simulated AWS environment)** with **GCP**.  
It demonstrates SQS-based decoupled messaging, a bridge component for cross-cloud communication, and Terraform-managed infrastructure.

## Architecture
- **LocalStack**: Simulates AWS services locally (SQS, DynamoDB).  
- **Bridge**: Polls SQS queues and triggers GCP functions.  
- **GCP Function**: Processes messages from SQS and writes to DynamoDB.  
- **Terraform**: Manages both local and cloud resources declaratively.

## Features
- SQS queue creation and message sending/receiving.
- Decoupled architecture via the bridge component.
- Infrastructure as Code with Terraform.
- Local testing before deploying to GCP.

## Requirements
- Docker & Docker Compose
- Python 3.x
- AWS CLI
- Terraform
- Git

## Setup
1. Start LocalStack:
   ```bash
   docker compose up --build

2. Create SQS queues:

aws --endpoint-url=http://localhost:4566 sqs create-queue --queue-name my-queue


3. Run the bridge component:

docker logs -f bridge


4. Send messages via Python script:

python send_message.py4

## Author
Sunkara Sowmya



