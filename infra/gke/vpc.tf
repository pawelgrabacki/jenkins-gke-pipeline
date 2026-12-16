#project vpc is defined
resource "google_compute_network" "vpc" {
  name                    = var.gcp_vpc_name
  auto_create_subnetworks = false

  lifecycle {
    prevent_destroy = false
  }
}

# subnet inside the VPC - VMs (like Jenkins) attach to a subnet, not to the VPC
resource "google_compute_subnetwork" "subnet" {
  name          = "${var.gcp_vpc_name}-subnet"
  network       = google_compute_network.vpc.id
  region        = var.gcp_region
  ip_cidr_range = "10.10.0.0/24"

  # extra IP ranges for GKE (VPC-native cluster): one for pods, one for services
  secondary_ip_range {
    range_name    = "gke-pods"
    ip_cidr_range = "10.20.0.0/16"
  }

  secondary_ip_range {
    range_name    = "gke-services"
    ip_cidr_range = "10.30.0.0/20"
  }
}

# allow SSH (22) and Jenkins UI (8080) only through Google IAP tunnel, only to VMs tagged "jenkins"
# connect with: gcloud compute ssh jenkins-vm --tunnel-through-iap
#               gcloud compute start-iap-tunnel jenkins-vm 8080 --local-host-port=localhost:8080
resource "google_compute_firewall" "jenkins" {
  name    = "${var.gcp_vpc_name}-allow-jenkins-iap"
  network = google_compute_network.vpc.id

  allow {
    protocol = "tcp"
    ports    = ["22", "8080"]
  }

  source_ranges = ["35.235.240.0/20"] # Google IAP address range
  target_tags   = ["jenkins"]
}
