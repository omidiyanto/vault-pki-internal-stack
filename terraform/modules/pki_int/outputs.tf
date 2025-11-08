output "intermediate_ca_certificate" {
  description = "Intermediate CA Certificate (bundle)"
  value       = vault_pki_secret_backend_root_sign_intermediate.intermediate.certificate
}

output "cert_issuer_policy_name" {
  description = "Name of the certificate issuer policy"
  value       = vault_policy.cert-issuer.name
}
