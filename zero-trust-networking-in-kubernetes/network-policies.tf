# =============================================================================
# 1. DEFAULT DENY POLICIES - Block all traffic by default in each namespace
# =============================================================================

resource "kubernetes_network_policy_v1" "deny_all_frontend" {
  metadata {
    name      = "deny-all"
    namespace = kubernetes_namespace_v1.frontend.metadata[0].name
  }
  spec {
    pod_selector {}
    policy_types = ["Ingress", "Egress"]
  }
}

resource "kubernetes_network_policy_v1" "deny_all_api" {
  metadata {
    name      = "deny-all"
    namespace = kubernetes_namespace_v1.api.metadata[0].name
  }
  spec {
    pod_selector {}
    policy_types = ["Ingress", "Egress"]
  }
}

resource "kubernetes_network_policy_v1" "deny_all_database" {
  metadata {
    name      = "deny-all"
    namespace = kubernetes_namespace_v1.database.metadata[0].name
  }
  spec {
    pod_selector {}
    policy_types = ["Ingress", "Egress"]
  }
}

# =============================================================================
# 2. DNS EGRESS POLICIES - Allow all pods to resolve DNS names
# =============================================================================

resource "kubernetes_network_policy_v1" "allow_dns_frontend" {
  metadata {
    name      = "allow-dns"
    namespace = kubernetes_namespace_v1.frontend.metadata[0].name
  }
  spec {
    pod_selector {}
    policy_types = ["Egress"]
    egress {
      to {
        namespace_selector {
          match_labels = {
            "kubernetes.io/metadata.name" = "kube-system"
          }
        }
        pod_selector {
          match_labels = {
            "k8s-app" = "kube-dns"
          }
        }
      }
      ports {
        port     = "53"
        protocol = "UDP"
      }
      ports {
        port     = "53"
        protocol = "TCP"
      }
    }
  }
}

resource "kubernetes_network_policy_v1" "allow_dns_api" {
  metadata {
    name      = "allow-dns"
    namespace = kubernetes_namespace_v1.api.metadata[0].name
  }
  spec {
    pod_selector {}
    policy_types = ["Egress"]
    egress {
      to {
        namespace_selector {
          match_labels = {
            "kubernetes.io/metadata.name" = "kube-system"
          }
        }
        pod_selector {
          match_labels = {
            "k8s-app" = "kube-dns"
          }
        }
      }
      ports {
        port     = "53"
        protocol = "UDP"
      }
      ports {
        port     = "53"
        protocol = "TCP"
      }
    }
  }
}

resource "kubernetes_network_policy_v1" "allow_dns_database" {
  metadata {
    name      = "allow-dns"
    namespace = kubernetes_namespace_v1.database.metadata[0].name
  }
  spec {
    pod_selector {}
    policy_types = ["Egress"]
    egress {
      to {
        namespace_selector {
          match_labels = {
            "kubernetes.io/metadata.name" = "kube-system"
          }
        }
        pod_selector {
          match_labels = {
            "k8s-app" = "kube-dns"
          }
        }
      }
      ports {
        port     = "53"
        protocol = "UDP"
      }
      ports {
        port     = "53"
        protocol = "TCP"
      }
    }
  }
}

# =============================================================================
# 3. EXPLICIT TRUST POLICIES - Allow specific app traffic
# =============================================================================

# --- Frontend to API ---

# Frontend can send traffic to API namespace
resource "kubernetes_network_policy_v1" "frontend_egress_to_api" {
  metadata {
    name      = "allow-egress-to-api"
    namespace = kubernetes_namespace_v1.frontend.metadata[0].name
  }
  spec {
    pod_selector {
      match_labels = { app = "frontend" }
    }
    policy_types = ["Egress"]
    egress {
      to {
        namespace_selector {
          match_labels = { tier = "api" }
        }
      }
      ports {
        port     = "80"
        protocol = "TCP"
      }
    }
  }
}

# API accepts traffic from frontend namespace
resource "kubernetes_network_policy_v1" "api_ingress_from_frontend" {
  metadata {
    name      = "allow-ingress-from-frontend"
    namespace = kubernetes_namespace_v1.api.metadata[0].name
  }
  spec {
    pod_selector {
      match_labels = { app = "api" }
    }
    policy_types = ["Ingress"]
    ingress {
      from {
        namespace_selector {
          match_labels = { tier = "frontend" }
        }
      }
      ports {
        port     = "80"
        protocol = "TCP"
      }
    }
  }
}

# --- API to Database ---

# API can send traffic to database namespace
resource "kubernetes_network_policy_v1" "api_egress_to_database" {
  metadata {
    name      = "allow-egress-to-database"
    namespace = kubernetes_namespace_v1.api.metadata[0].name
  }
  spec {
    pod_selector {
      match_labels = { app = "api" }
    }
    policy_types = ["Egress"]
    egress {
      to {
        namespace_selector {
          match_labels = { tier = "database" }
        }
      }
      ports {
        port     = "80"
        protocol = "TCP"
      }
    }
  }
}

# Database accepts traffic from API namespace
resource "kubernetes_network_policy_v1" "database_ingress_from_api" {
  metadata {
    name      = "allow-ingress-from-api"
    namespace = kubernetes_namespace_v1.database.metadata[0].name
  }
  spec {
    pod_selector {
      match_labels = { app = "database" }
    }
    policy_types = ["Ingress"]
    ingress {
      from {
        namespace_selector {
          match_labels = { tier = "api" }
        }
      }
      ports {
        port     = "80"
        protocol = "TCP"
      }
    }
  }
}