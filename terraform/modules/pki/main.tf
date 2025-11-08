# PKI Root CA Only
resource "vault_mount" "pki" {
  path        = var.pki_path
  type        = "pki"
  description = var.root_ca_description
  default_lease_ttl_seconds = var.server_cert_ttl
  max_lease_ttl_seconds     = var.root_cert_ttl
}

resource "vault_pki_secret_backend_root_cert" "root_ca" {
  backend     = vault_mount.pki.path
  type        = "internal"
  common_name = var.root_ca_common_name
  ttl         = var.root_cert_ttl
  issuer_name = var.root_cert_name
  key_type    = var.key_type
  key_bits    = var.key_bits
}

resource "vault_pki_secret_backend_issuer" "root_ca" {
  backend     = vault_mount.pki.path
  issuer_ref  = vault_pki_secret_backend_root_cert.root_ca.issuer_id
  issuer_name = vault_pki_secret_backend_root_cert.root_ca.issuer_name
  revocation_signature_algorithm = "SHA256WithRSA"
}

resource "vault_pki_secret_backend_config_urls" "config-urls" {
  backend                = vault_mount.pki.path
  issuing_certificates   = ["${var.vault_addr}/v1/${var.pki_path}/ca"]
  crl_distribution_points = ["${var.vault_addr}/v1/${var.pki_path}/crl"]
}

resource "vault_policy" "pki-policy" {
  name = var.pki_policy_name
  policy = <<EOT
path "sys/mounts/*" { capabilities = [ "create", "read", "update", "delete", "list" ] }
path "sys/mounts" { capabilities = [ "read", "list" ] }
path "${var.pki_path}/*" { capabilities = [ "create", "read", "update", "delete", "list", "sudo" ] }
EOT
}

resource "local_file" "root_ca_cert" {
  content  = vault_pki_secret_backend_root_cert.root_ca.certificate
  filename = "ca.crt"
}
