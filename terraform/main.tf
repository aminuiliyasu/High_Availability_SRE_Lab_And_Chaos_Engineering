terraform {
  required_version = ">= 1.0"
  
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

# Enable required GCP APIs
resource "google_project_service" "container_api" {
  service            = "container.googleapis.com"
  disable_on_destroy = false
}

resource "google_project_service" "compute_api" {
  service            = "compute.googleapis.com"
  disable_on_destroy = false
}

resource "google_project_service" "monitoring_api" {
  service            = "monitoring.googleapis.com"
  disable_on_destroy = false
}

resource "google_project_service" "logging_api" {
  service            = "logging.googleapis.com"
  disable_on_destroy = false
}

# GKE Cluster optimized for service mesh and observability
resource "google_container_cluster" "sre_lab" {
  name     = var.cluster_name
  location = var.zone

  # Remove default node pool to use custom node pools
  remove_default_node_pool = true
  initial_node_count       = 0

  # Network configuration
  network    = "default"
  subnetwork = "default"

  # Enable workload identity for better security
  workload_identity_config {
    workload_pool = "${var.project_id}.svc.id.goog"
  }

  # Enable vertical pod autoscaling
  vertical_pod_autoscaling {
    enabled = true
  }

  # Enable horizontal pod autoscaling
  addons_config {
    horizontal_pod_autoscaling {
      disabled = false
    }
    http_load_balancing {
      disabled = false
    }
    # Enable network policy for service mesh
    network_policy_config {
      disabled = false
    }
  }

  # Enable network policy
  network_policy {
    enabled = true
  }

  # Release channel for automatic upgrades
  release_channel {
    channel = "REGULAR"
  }

  # Enable logging and monitoring
  logging_service    = "logging.googleapis.com/kubernetes"
  monitoring_service = "monitoring.googleapis.com/kubernetes"

  # Resource labels
  resource_labels = {
    environment = "sre-lab"
    managed-by  = "terraform"
    project     = "high-availability-sre"
  }

  depends_on = [
    google_project_service.container_api,
    google_project_service.compute_api,
    google_project_service.monitoring_api,
    google_project_service.logging_api
  ]
}

# Node pool for general workloads
resource "google_container_node_pool" "general" {
  name     = "general-pool"
  cluster  = google_container_cluster.sre_lab.name
  location = var.zone

  autoscaling {
    min_node_count = var.min_node_count
    max_node_count = var.max_node_count
  }

  node_config {
    machine_type = var.node_machine_type
    disk_size_gb = 50
    disk_type    = "pd-standard"

    oauth_scopes = [
      "https://www.googleapis.com/auth/cloud-platform",
      "https://www.googleapis.com/auth/compute",
      "https://www.googleapis.com/auth/devstorage.read_write",
      "https://www.googleapis.com/auth/logging.write",
      "https://www.googleapis.com/auth/monitoring",
    ]

    labels = {
      workload = "general"
      pool     = "general"
    }

    # Enable workload identity
    workload_metadata_config {
      mode = "GKE_METADATA"
    }

    # Taints for dedicated workloads (optional)
    # taint {
    #   key    = "workload"
    #   value  = "general"
    #   effect = "NO_SCHEDULE"
    # }
  }

  management {
    auto_repair  = true
    auto_upgrade = true
  }
}

# Node pool for observability stack (Prometheus, Grafana, Loki)
resource "google_container_node_pool" "observability" {
  name     = "observability-pool"
  cluster  = google_container_cluster.sre_lab.name
  location = var.zone

  autoscaling {
    min_node_count = 1
    max_node_count = 3
  }

  node_config {
    machine_type = var.observability_machine_type
    disk_size_gb = 100
    disk_type    = "pd-ssd"

    oauth_scopes = [
      "https://www.googleapis.com/auth/cloud-platform",
      "https://www.googleapis.com/auth/compute",
      "https://www.googleapis.com/auth/devstorage.read_write",
      "https://www.googleapis.com/auth/logging.write",
      "https://www.googleapis.com/auth/monitoring",
    ]

    labels = {
      workload = "observability"
      pool     = "observability"
    }

    workload_metadata_config {
      mode = "GKE_METADATA"
    }
  }

  management {
    auto_repair  = true
    auto_upgrade = true
  }
}
