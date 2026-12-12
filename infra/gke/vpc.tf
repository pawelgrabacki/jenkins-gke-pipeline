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
}

# allow SSH (22) and Jenkins UI (8080) from your IP, only to VMs tagged "jenkins"
resource "google_compute_firewall" "jenkins" {
  name    = "${var.gcp_vpc_name}-allow-jenkins"
  network = google_compute_network.vpc.id

  allow {
    protocol = "tcp"
    ports    = ["22", "8080"]
  }

  source_ranges = [var.my_ip_cidr]
  target_tags   = ["jenkins"]
}
