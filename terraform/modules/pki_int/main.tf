# PKI Intermediate CA Only
resource "vault_mount" "pki_int" {
  path        = var.pki_int_path
  type        = "pki"
  description = var.int_ca_description
  default_lease_ttl_seconds = var.server_cert_ttl
  max_lease_ttl_seconds     = var.int_cert_ttl
}

resource "vault_pki_secret_backend_intermediate_cert_request" "csr-request" {
  backend     = vault_mount.pki_int.path
  type        = "internal"
  common_name = var.int_ca_common_name
  key_type    = var.key_type
  key_bits    = var.key_bits
}

resource "vault_pki_secret_backend_root_sign_intermediate" "intermediate" {
  backend     = var.root_pki_backend
  common_name = vault_pki_secret_backend_intermediate_cert_request.csr-request.common_name
  csr         = vault_pki_secret_backend_intermediate_cert_request.csr-request.csr
  format      = "pem_bundle"
  ttl         = var.int_cert_ttl
  issuer_ref  = var.root_issuer_ref
}

resource "vault_pki_secret_backend_intermediate_set_signed" "intermediate" {
  backend     = vault_mount.pki_int.path
  certificate = vault_pki_secret_backend_root_sign_intermediate.intermediate.certificate
}
resource "vault_pki_secret_backend_issuer" "intermediate" {
  backend     = vault_mount.pki_int.path
  issuer_ref  = vault_pki_secret_backend_intermediate_set_signed.intermediate.imported_issuers[0]
  issuer_name = var.intermediate_cert_name
}

resource "vault_pki_secret_backend_role" "intermediate_role" {
  backend                     = vault_mount.pki_int.path
  issuer_ref                  = vault_pki_secret_backend_issuer.intermediate.issuer_ref
  name                        = var.role_name
  ttl                         = var.server_cert_ttl
  max_ttl                     = var.server_cert_max_ttl
  allow_ip_sans               = true
  key_type                    = var.key_type
  key_bits                    = var.key_bits
  allow_subdomains            = true
  allow_any_name              = true
  allow_glob_domains          = true
  allow_localhost             = true
  allow_wildcard_certificates = true
  enforce_hostnames           = true
}

resource "vault_policy" "cert-issuer" {
  name = var.cert_issuer_policy_name
  policy = <<EOT
path "${var.pki_int_path}*" { capabilities = ["read", "list"] }
path "${var.pki_int_path}/sign/${var.role_name}" { capabilities = ["create", "update"] }
path "${var.pki_int_path}/issue/${var.role_name}" { capabilities = ["create"] }
EOT
}
