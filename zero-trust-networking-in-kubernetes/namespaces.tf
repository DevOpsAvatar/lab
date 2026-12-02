resource "kubernetes_namespace_v1" "frontend" {
  metadata {
    name = "frontend"
    labels = {
      "app.kubernetes.io/part-of" = "zero-trust-demo"
      "tier"                      = "frontend"
    }
  }
}

resource "kubernetes_namespace_v1" "api" {
  metadata {
    name = "api"
    labels = {
      "app.kubernetes.io/part-of" = "zero-trust-demo"
      "tier"                      = "api"
    }
  }
}

resource "kubernetes_namespace_v1" "database" {
  metadata {
    name = "database"
    labels = {
      "app.kubernetes.io/part-of" = "zero-trust-demo"
      "tier"                      = "database"
    }
  }
}
