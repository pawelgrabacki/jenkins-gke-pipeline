# GKE initial definition

resource "google_container_cluster" "gke" {
  name               = "jenkins-gke-cluster"
  location           = var.gcp_zone
  initial_node_count = 1

}
