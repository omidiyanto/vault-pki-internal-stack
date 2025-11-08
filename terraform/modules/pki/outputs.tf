output "root_ca_certificate" {
  description = "Root CA Certificate"
  value       = vault_pki_secret_backend_root_cert.root_ca.certificate
}

output "root_issuer_id" {
  description = "Issuer ID of the Root CA"
  value       = vault_pki_secret_backend_root_cert.root_ca.issuer_id
}
