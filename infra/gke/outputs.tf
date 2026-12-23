output "gke_cluster_name" {
  description = "The name of the GKE cluster"
  value       = google_container_cluster.gke.name
}
output "test_bucket_url" {
  value = google_storage_bucket.test_bucket.url
}
