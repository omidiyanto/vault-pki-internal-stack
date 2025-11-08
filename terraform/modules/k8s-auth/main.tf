locals {
  clusters_map = { for c in var.clusters : c.name => c }
}

resource "vault_auth_backend" "k8s" {
  for_each    = local.clusters_map
  type        = "kubernetes"
  path        = each.value.vault_auth_path
  description = "Kubernetes auth for cluster ${each.key}"
}

resource "vault_kubernetes_auth_backend_config" "k8s" {
  for_each = local.clusters_map
  backend  = vault_auth_backend.k8s[each.key].path
  
  kubernetes_host    = each.value.kubernetes_host
  
  # Use content directly, no 'file()' function
  kubernetes_ca_cert = file("${path.module}/${each.value.kubernetes_ca_cert_path}")
  token_reviewer_jwt = each.value.token_reviewer_jwt_content
}

resource "vault_kubernetes_auth_backend_role" "cert_manager" {
  for_each = local.clusters_map

  backend = vault_auth_backend.k8s[each.key].path
  role_name = var.k8s_auth_role_name
  
  # Defaulting to wildcard, can be overridden
  bound_service_account_names    = ["*"] 
  bound_service_account_namespaces = ["*"]
  
  token_policies = [var.cert_issuer_policy_name]
  token_ttl      = 86400
}