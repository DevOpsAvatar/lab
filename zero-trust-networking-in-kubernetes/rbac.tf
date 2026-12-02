resource "kubernetes_service_account_v1" "developer" {
  metadata {
    name      = "developer"
    namespace = kubernetes_namespace_v1.frontend.metadata[0].name
  }
}

resource "kubernetes_role_v1" "developer_frontend" {
  metadata {
    name      = "developer-role"
    namespace = kubernetes_namespace_v1.frontend.metadata[0].name
  }

  rule {
    api_groups = [""]
    resources  = ["pods"]
    verbs      = ["get", "list", "watch"]
  }

  rule {
    api_groups = [""]
    resources  = ["services"]
    verbs      = ["get", "list", "watch"]
  }
}

resource "kubernetes_role_binding_v1" "developer_frontend" {
  metadata {
    name      = "developer-binding"
    namespace = kubernetes_namespace_v1.frontend.metadata[0].name
  }

  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "Role"
    name      = kubernetes_role_v1.developer_frontend.metadata[0].name
  }

  subject {
    kind      = "ServiceAccount"
    name      = kubernetes_service_account_v1.developer.metadata[0].name
    namespace = kubernetes_namespace_v1.frontend.metadata[0].name
  }
}
