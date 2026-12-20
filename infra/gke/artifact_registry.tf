# Artifact Registry for app image

resource "google_artifact_registry_repository" "app" {
  location      = var.gcp_region
  repository_id = "app-images"
  format        = "DOCKER"
}