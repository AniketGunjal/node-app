resource "kubernetes_namespace_v1" "app" {
  metadata {
    name = "node-app"
    labels = {
      app         = "node-app"
      managed-by  = "terraform"
    }
  }
}

resource "kubernetes_deployment_v1" "app" {
  metadata {
    name      = "node-app"
    namespace = kubernetes_namespace_v1.app.metadata[0].name
    labels    = { app = "node-app" }
  }

  spec {
    replicas = 2

    selector {
      match_labels = { app = "node-app" }
    }

    template {
      metadata {
        labels = { app = "node-app" }
      }

      spec {
        container {
          name              = "node-app"
          image             = var.image
          image_pull_policy = "Always"

          port {
            container_port = 3000
          }

          readiness_probe {
            http_get {
              path = "/health"
              port = 3000
            }
            initial_delay_seconds = 5
            period_seconds        = 10
          }

          liveness_probe {
            http_get {
              path = "/health"
              port = 3000
            }
            initial_delay_seconds = 15
            period_seconds        = 20
          }

          resources {
            requests = {
              cpu    = "50m"
              memory = "64Mi"
            }
            limits = {
              cpu    = "250m"
              memory = "128Mi"
            }
          }
        }
      }
    }
  }
}

resource "kubernetes_service_v1" "app" {
  metadata {
    name      = "node-app"
    namespace = kubernetes_namespace_v1.app.metadata[0].name
  }

  spec {
    selector = { app = "node-app" }

    port {
      port        = 80
      target_port = 3000
    }

    type = "ClusterIP"
  }
}
