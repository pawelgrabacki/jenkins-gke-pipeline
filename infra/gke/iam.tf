resource "google_service_account" "jenkins-sa" {
  account_id   = "jenkins-sa"
  display_name = "Jenkins"
}
# grant the Jenkins service account permission to push images to the Artifact Registry
resource "google_artifact_registry_repository_iam_member" "jenkins_push" {
  location   = google_artifact_registry_repository.app.location
  repository = google_artifact_registry_repository.app.name
  role       = "roles/artifactregistry.writer"
  member     = "serviceAccount:${google_service_account.jenkins-sa.email}"
}

# grant the Jenkins service account permission to deploy to GKE
resource "google_project_iam_member" "jenkins_gke_deploy" {
  project = var.gcp_project_id
  role    = "roles/container.developer"
  member  = "serviceAccount:${google_service_account.jenkins-sa.email}"
}