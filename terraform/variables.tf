variable "gcp_project_id" {}
variable "gcp_region" {
  default = "us-central1"
}
variable "db_password" {
  description = "Database password"
  type        = string
}