# testbucket hello world

resource "google_storage_bucket" "test_bucket" {
  name     = var.gcp_bucket_name
  location = var.gcp_region

  uniform_bucket_level_access = true

  # lets "terraform destroy" delete the bucket even if it has files in it
  force_destroy = true
}

output "test_bucket_url" {
  value = google_storage_bucket.test_bucket.url
}
