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
variable "my_ip_cidr" {
  description = "Your public IP in CIDR form (e.g. 1.2.3.4/32) - allowed to reach Jenkins"
  type        = string
}

#  test bucket hello world :)

variable "gcp_bucket_name" {
  description = "GCP test bucket name"
  type        = string
}

