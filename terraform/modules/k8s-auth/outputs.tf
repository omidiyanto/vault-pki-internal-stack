output "kubernetes_auth_backend_paths" {
  description = "Map of cluster names to their Vault auth backend paths."
  value       = { for k, v in vault_auth_backend.k8s : k => v.path }
}