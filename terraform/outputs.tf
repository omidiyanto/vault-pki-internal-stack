output "certificates" {
  description = "Map of all created certificates."
  value = {
    for k, cert in module.request_cert : k => {
      certificate   = cert.certificate
      private_key   = cert.private_key
      ca_chain      = cert.ca_chain
      serial_number = cert.serial_number
    }
  }
  sensitive = true
}

output "root_ca_certificate" {
  description = "Root CA Certificate (only if enable_pki = true)"
  value       = try(module.pki[0].root_ca_certificate, "PKI setup not enabled")
}

output "intermediate_ca_certificate" {
  description = "Intermediate CA Certificate (only if enable_pki_int = true)"
  value       = try(module.pki_int[0].intermediate_ca_certificate, "PKI setup not enabled")
}