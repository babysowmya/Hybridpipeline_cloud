# Hybrid Cloud Data Pipeline (LocalStack + GCP)

## 📌 Overview

This project demonstrates a **Hybrid Cloud Data Pipeline** integrating AWS services (via LocalStack) with Google Cloud Platform (GCP).

The pipeline captures file upload events from S3, processes them through SQS, forwards them to GCP Pub/Sub using a bridge service, and finally processes the data using a Cloud Function logic (tested locally) to store results in DynamoDB.

---

## 🏗️ Architecture

```
S3 (LocalStack)
   ↓
SQS (LocalStack)
   ↓
Bridge Application (Python)
   ↓
GCP Pub/Sub
   ↓
Cloud Function (Local Simulation)
   ↓
DynamoDB (LocalStack)

---

## 🧰 Tech Stack

* AWS (LocalStack)

  * S3
  * SQS
  * DynamoDB
* Google Cloud Platform (GCP)

  * Pub/Sub
* Python

  * boto3
  * google-cloud-pubsub
* Docker
* AWS CLI / awslocal
* gcloud CLI

---

## 📁 Project Structure

```
hybrid-cloud-pipeline/
│
├── bridge/
│   └── app.py                 # Bridge: SQS → Pub/Sub
│
├── src/
│   └── processor_function/
│       ├── main.py            # Cloud Function logic
│       └── requirements.txt
│
├── terraform/
│   ├── providers.tf
│   ├── localstack.tf
│   └── gcp.tf                # (optional / partial)
│
├── docker-compose.yml
├── .env.example
└── README.md
```

---

## Setup Instructions (Windows CMD)

### 1️⃣ Start LocalStack

docker-compose up -d

### 2️⃣ Create S3 Bucket

awslocal s3 mb s3://my-bucket


### 3️⃣ Create SQS Queue

awslocal sqs create-queue --queue-name my-queue

### 4️⃣ Configure S3 → SQS Notification

awslocal s3api put-bucket-notification-configuration ^
--bucket my-bucket ^
--notification-configuration "{\"QueueConfigurations\":[{\"QueueArn\":\"arn:aws:sqs:us-east-1:000000000000:my-queue\",\"Events\":[\"s3:ObjectCreated:*\"]}]}"


### 5️⃣ Test S3 Upload

echo hello > test.txt
awslocal s3 cp test.txt s3://my-bucket/


### 6️⃣ Verify SQS Message

awslocal sqs receive-message --queue-url http://localhost:4566/000000000000/my-queue

## ☁️ GCP Setup

### 1️⃣ Login and Set Project

gcloud auth login
gcloud config set project hybrid-cloud-pipeline-487314

### 2️⃣ Enable Services

gcloud services enable pubsub.googleapis.com

### 3️⃣ Create Pub/Sub Topic

gcloud pubsub topics create localstack-events

### 4️⃣ Create Subscription

gcloud pubsub subscriptions create localstack-sub --topic=localstack-events

## 🔐 Authentication Setup (GCP)

gcloud iam service-accounts create bridge-sa

gcloud projects add-iam-policy-binding hybrid-cloud-pipeline-487314 ^
--member="serviceAccount:bridge-sa@hybrid-cloud-pipeline-487314.iam.gserviceaccount.com" ^
--role="roles/pubsub.publisher"

gcloud iam service-accounts keys create key.json ^
--iam-account=bridge-sa@hybrid-cloud-pipeline-487314.iam.gserviceaccount.com

set GOOGLE_APPLICATION_CREDENTIALS=C:\Users\dell\hybrid-cloud-pipeline\key.json


## 🔁 Run Bridge (SQS → Pub/Sub)

Open a **new CMD window**:

python bridge\app.py

### Output Example:

Bridge started...
Received from SQS
Sent to Pub/Sub
Deleted from SQS

## 📩 Verify Pub/Sub Messages

gcloud pubsub subscriptions pull localstack-sub --auto-ack

## 🗄️ DynamoDB Setup

awslocal dynamodb create-table ^
--table-name your-table-name ^
--attribute-definitions AttributeName=id,AttributeType=S ^
--key-schema AttributeName=id,KeyType=HASH ^
--billing-mode PAY_PER_REQUEST

## ⚙️ Cloud Function (Local Simulation)

> ⚠️ Due to GCP billing restrictions, Cloud Function deployment was not possible.
> The function logic is implemented and tested locally.

---

### Run Function Locally

```bash
cd src\processor_function
python
```

Then run:

```python
from main import process_event

event = {
    "data": b"dGVzdCBtZXNzYWdl"
}

process_event(event, None)
```

---

## ✅ Verify DynamoDB Data

```bash
awslocal dynamodb scan --table-name your-table-name
```

---

## 📊 Final Working Flow

```
S3 Upload
   ↓
SQS Message
   ↓
Bridge Application
   ↓
Pub/Sub Topic
   ↓
Function Logic (Local)
   ↓
DynamoDB Storage
```

## Author
Sunkara Sowmya
