#############################################
# GCP PROVIDER
#############################################
provider "google" {
  project = var.gcp_project_id
  region  = var.gcp_region
}

#############################################
# PUB/SUB TOPIC
#############################################
resource "google_pubsub_topic" "localstack_events" {
  name = "localstack-events"
}

#############################################
# CLOUD SQL (POSTGRESQL)
#############################################
resource "google_sql_database_instance" "postgres_instance" {
  name             = "hybrid-postgres-instance"
  database_version = "POSTGRES_14"
  region           = var.gcp_region

  deletion_protection = false

  settings {
    tier = "db-f1-micro"

    ip_configuration {
      ipv4_enabled = true

      authorized_networks {
        name  = "all"
        value = "0.0.0.0/0"   # Demo only
      }
    }
  }
}

#############################################
# DATABASE
#############################################
resource "google_sql_database" "pipelinedb" {
  name     = "pipelinedb"
  instance = google_sql_database_instance.postgres_instance.name
}

#############################################
# DATABASE USER
#############################################
resource "google_sql_user" "db_user" {
  name     = "pipeline_user"
  instance = google_sql_database_instance.postgres_instance.name
  password = var.db_password
}

#############################################
# CREATE TABLE (records)
#############################################
resource "null_resource" "create_table" {
  depends_on = [
    google_sql_database.pipelinedb,
    google_sql_user.db_user
  ]

  provisioner "local-exec" {
    command = <<EOT
psql "host=${google_sql_database_instance.postgres_instance.public_ip_address} \
user=${google_sql_user.db_user.name} \
password=${var.db_password} \
dbname=pipelinedb" -c "
CREATE TABLE IF NOT EXISTS records (
  id SERIAL PRIMARY KEY,
  data JSONB,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);"
EOT
  }
}

#############################################
# STORAGE BUCKET (FOR FUNCTION CODE)
#############################################
resource "google_storage_bucket" "function_bucket" {
  name     = "${var.gcp_project_id}-function-bucket"
  location = var.gcp_region
}

#############################################
# ZIP FUNCTION CODE
#############################################
resource "archive_file" "function_zip" {
  type        = "zip"
  source_dir  = "${path.module}/../src/processor_function"
  output_path = "${path.module}/function.zip"
}

#############################################
# UPLOAD ZIP TO BUCKET
#############################################
resource "google_storage_bucket_object" "function_archive" {
  name   = "function.zip"
  bucket = google_storage_bucket.function_bucket.name
  source = archive_file.function_zip.output_path
}

#############################################
# CLOUD FUNCTION
#############################################
resource "google_cloudfunctions_function" "processor_function" {
  name        = "process-events"
  runtime     = "python39"
  entry_point = "process_event"
  region      = var.gcp_region

  available_memory_mb = 256
  timeout             = 60

  source_archive_bucket = google_storage_bucket.function_bucket.name
  source_archive_object = google_storage_bucket_object.function_archive.name

  trigger_topic = google_pubsub_topic.localstack_events.name

  environment_variables = {
    DB_HOST             = google_sql_database_instance.postgres_instance.public_ip_address
    DB_USER             = google_sql_user.db_user.name
    DB_PASS             = var.db_password
    LOCALSTACK_ENDPOINT = "http://localstack:4566"
  }

  depends_on = [
    google_sql_database_instance.postgres_instance
  ]
}

#############################################
# PUB/SUB IAM (ALLOW ACCESS)
#############################################
resource "google_pubsub_topic_iam_binding" "pubsub_binding" {
  topic = google_pubsub_topic.localstack_events.name

  role = "roles/pubsub.publisher"

  members = [
    "allUsers"
  ]
}

#############################################
# OUTPUTS
#############################################
output "pubsub_topic" {
  value = google_pubsub_topic.localstack_events.name
}

output "cloud_sql_ip" {
  value = google_sql_database_instance.postgres_instance.public_ip_address
}

output "function_name" {
  value = google_cloudfunctions_function.processor_function.name
}