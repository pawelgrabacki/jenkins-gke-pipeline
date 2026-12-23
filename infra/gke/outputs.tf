#TF outputs for GKE infra
output "gke_cluster_name" {
  description = "The name of the GKE cluster"
  value       = google_container_cluster.gke.name
}

output "app_image_repo_name" {
  description = "Artifact Registry repository for app images"
  value       = google_artifact_registry_repository.app.name
}

output "test_bucket_url" {
  description = "Test bucket URL (temporary, will be removed)"
  value       = google_storage_bucket.test_bucket.url
}