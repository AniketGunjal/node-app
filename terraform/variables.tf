variable "image" {
  description = "Fully qualified, versioned application image"
  type        = string
}

variable "kubeconfig_path" {
  description = "Path to the Kubernetes kubeconfig file"
  type        = string
}
