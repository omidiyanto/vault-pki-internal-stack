variable "clusters" {
  description = "List of Kubernetes cluster auth configurations with cert content."
  type = list(object({
    name                       = string
    vault_auth_path            = string
    kubernetes_host            = string
    kubernetes_ca_cert_path = string # Changed from _path
    token_reviewer_jwt_content = string # Changed from _path
  }))
}

variable "cert_issuer_policy_name" {
  description = "Name of the policy to grant to the role"
  type        = string
}
variable "k8s_auth_role_name" {
  description = "Name of the K8s auth role to create"
  type        = string
}