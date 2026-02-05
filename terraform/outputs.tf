output "cluster_name" {
  description = "GKE Cluster Name"
  value       = google_container_cluster.sre_lab.name
}

output "cluster_location" {
  description = "GKE Cluster Location"
  value       = google_container_cluster.sre_lab.location
}

output "cluster_endpoint" {
  description = "GKE Cluster Endpoint"
  value       = google_container_cluster.sre_lab.endpoint
  sensitive   = true
}

output "cluster_ca_certificate" {
  description = "GKE Cluster CA Certificate"
  value       = google_container_cluster.sre_lab.master_auth[0].cluster_ca_certificate
  sensitive   = true
}

output "get_credentials_command" {
  description = "Command to get cluster credentials"
  value       = "gcloud container clusters get-credentials ${google_container_cluster.sre_lab.name} --location ${google_container_cluster.sre_lab.location} --project ${var.project_id}"
}

output "project_id" {
  description = "GCP Project ID"
  value       = var.project_id
}
