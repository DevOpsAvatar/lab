# Frontend Deployment and Service
resource "kubernetes_deployment_v1" "frontend" {
  metadata {
    name      = "frontend"
    namespace = kubernetes_namespace_v1.frontend.metadata[0].name
    labels = {
      app  = "frontend"
      tier = "frontend"
    }
  }

  spec {
    replicas = 1
    selector {
      match_labels = {
        app = "frontend"
      }
    }
    template {
      metadata {
        labels = {
          app  = "frontend"
          tier = "frontend"
        }
      }
      spec {
        container {
          name  = "frontend"
          image = "nginx:1.27-alpine"
          port {
            container_port = 80
          }
        }
      }
    }
  }
}

resource "kubernetes_service_v1" "frontend" {
  metadata {
    name      = "frontend-svc"
    namespace = kubernetes_namespace_v1.frontend.metadata[0].name
  }
  spec {
    selector = {
      app = "frontend"
    }
    port {
      port        = 80
      target_port = 80
    }
  }
}

# API Deployment and Service
resource "kubernetes_deployment_v1" "api" {
  metadata {
    name      = "api"
    namespace = kubernetes_namespace_v1.api.metadata[0].name
    labels = {
      app  = "api"
      tier = "api"
    }
  }

  spec {
    replicas = 1
    selector {
      match_labels = {
        app = "api"
      }
    }
    template {
      metadata {
        labels = {
          app  = "api"
          tier = "api"
        }
      }
      spec {
        container {
          name  = "api"
          image = "nginx:1.27-alpine"
          port {
            container_port = 80
          }
        }
      }
    }
  }
}

resource "kubernetes_service_v1" "api" {
  metadata {
    name      = "api-svc"
    namespace = kubernetes_namespace_v1.api.metadata[0].name
  }
  spec {
    selector = {
      app = "api"
    }
    port {
      port        = 80
      target_port = 80
    }
  }
}

# Database Deployment and Service
resource "kubernetes_deployment_v1" "database" {
  metadata {
    name      = "database"
    namespace = kubernetes_namespace_v1.database.metadata[0].name
    labels = {
      app  = "database"
      tier = "database"
    }
  }

  spec {
    replicas = 1
    selector {
      match_labels = {
        app = "database"
      }
    }
    template {
      metadata {
        labels = {
          app  = "database"
          tier = "database"
        }
      }
      spec {
        container {
          name  = "database"
          image = "nginx:1.27-alpine"
          port {
            container_port = 80
          }
        }
      }
    }
  }
}

resource "kubernetes_service_v1" "database" {
  metadata {
    name      = "database-svc"
    namespace = kubernetes_namespace_v1.database.metadata[0].name
  }
  spec {
    selector = {
      app = "database"
    }
    port {
      port        = 80
      target_port = 80
    }
  }
}