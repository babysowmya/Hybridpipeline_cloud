#############################################
# S3 BUCKET
#############################################
resource "aws_s3_bucket" "bucket" {
  bucket = "hybrid-cloud-bucket"
}

#############################################
# SQS QUEUE
#############################################
resource "aws_sqs_queue" "queue" {
  name = "data-processing-queue"
}

#############################################
# DYNAMODB TABLE
#############################################
resource "aws_dynamodb_table" "table" {
  name         = "processed-records"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "recordId"

  attribute {
    name = "recordId"
    type = "S"
  }
}

#############################################
# SQS POLICY (REQUIRED for S3 to send messages)
#############################################
resource "aws_sqs_queue_policy" "queue_policy" {
  queue_url = aws_sqs_queue.queue.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowS3SendMessage"
        Effect = "Allow"
        Principal = "*"
        Action = "sqs:SendMessage"
        Resource = aws_sqs_queue.queue.arn
        Condition = {
          ArnEquals = {
            "aws:SourceArn" = aws_s3_bucket.bucket.arn
          }
        }
      }
    ]
  })
}

#############################################
# S3 → SQS NOTIFICATION (CRITICAL)
#############################################
resource "aws_s3_bucket_notification" "bucket_notification" {
  bucket = aws_s3_bucket.bucket.id

  queue {
    queue_arn = aws_sqs_queue.queue.arn
    events    = ["s3:ObjectCreated:*"]
  }

  depends_on = [aws_sqs_queue_policy.queue_policy]
}