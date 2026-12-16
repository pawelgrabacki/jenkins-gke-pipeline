# GKE initial definition

resource "google_container_cluster" "gke" {
  name               = "jenkins-gke-cluster"
  location           = var.gcp_zone
  initial_node_count = 1

  # put the cluster in our own VPC instead of the "default" network
  network    = google_compute_network.vpc.id
  subnetwork = google_compute_subnetwork.subnet.id

  # pods and services get IPs from the subnet's secondary ranges (vpc.tf)
  ip_allocation_policy {
    cluster_secondary_range_name  = "gke-pods"
    services_secondary_range_name = "gke-services"
  }

  # allow "terraform destroy" (the Google provider blocks deleting clusters by default)
  deletion_protection = false
}
