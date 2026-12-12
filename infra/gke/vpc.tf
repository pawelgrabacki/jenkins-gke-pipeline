#project vpc is defined
resource "google_compute_network" "vpc" {
  name  = var.gcp_vpc_name
  auto_create_subnetworks = false


  lifecycle{
    prevent_destroy = false
  }
}




