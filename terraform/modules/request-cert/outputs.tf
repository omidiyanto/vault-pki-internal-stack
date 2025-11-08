output "certificate" {
  description = "The PEM-formatted certificate."
  value       = vault_pki_secret_backend_cert.cert.certificate
}
output "private_key" {
  description = "The PEM-formatted private key."
  value       = vault_pki_secret_backend_cert.cert.private_key
  sensitive   = true
}
output "ca_chain" {
  description = "The CA chain for the certificate."
  value       = vault_pki_secret_backend_cert.cert.ca_chain
}
output "serial_number" {
  description = "The serial number of the certificate."
  value       = vault_pki_secret_backend_cert.cert.serial_number
}