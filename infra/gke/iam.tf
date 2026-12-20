resource "google_service_account" "jenkins-sa" {
  account_id   = "jenkins-sa"
  display_name = "Jenkins"
}

resource "google_artifact_registry_repository_iam_member" "jenkins-sa-storage-admin" {
  location   = google_artifact_registry_repository.app.location
  repository = google_artifact_registry_repository.app.name
  role       = "roles/artifactregistry.writer"
  member     = "serviceAccount:${google_service_account.jenkins-sa.email}"
}