# variables for now 

variable "gcp_project_id" {
  description = "GCP project ID"
  type        = string
}

variable "gcp_region" {
  description = "GCP region"
  type        = string
}

variable "gcp_vpc_name" {
  description = "GCP vpc name"
  type        = string
}
#  test bucket hello world :)

variable "gcp_bucket_name" {
  description = "GCP test bucket name"
  type        = string
}

variable "gcp_zone" {
  description = "GCP zone for the zonal GKE cluster"
  type        = string
}

