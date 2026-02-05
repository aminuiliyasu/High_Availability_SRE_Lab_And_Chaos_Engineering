variable "project_id" {
  description = "GCP Project ID"
  type        = string
  default     = "sre-lab-project"
}

variable "region" {
  description = "GCP Region"
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "GCP Zone"
  type        = string
  default     = "us-central1-a"
}

variable "cluster_name" {
  description = "GKE Cluster Name"
  type        = string
  default     = "sre-lab-cluster"
}

variable "node_machine_type" {
  description = "Machine type for general workload nodes"
  type        = string
  default     = "e2-standard-4"
}

variable "observability_machine_type" {
  description = "Machine type for observability stack nodes"
  type        = string
  default     = "e2-standard-4"
}

variable "min_node_count" {
  description = "Minimum number of nodes in general pool"
  type        = number
  default     = 2
}

variable "max_node_count" {
  description = "Maximum number of nodes in general pool"
  type        = number
  default     = 10
}

variable "enable_istio" {
  description = "Enable Istio service mesh (installed separately via istioctl)"
  type        = bool
  default     = true
}

variable "enable_observability" {
  description = "Enable observability stack (Prometheus, Grafana, Loki)"
  type        = bool
  default     = true
}

variable "enable_chaos_mesh" {
  description = "Enable Chaos Mesh for chaos engineering"
  type        = bool
  default     = true
}
