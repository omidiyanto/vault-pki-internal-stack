resource "vault_pki_secret_backend_cert" "cert" {
  backend     = var.pki_int_path
  name        = var.role_name
  
  common_name = var.common_name
  alt_names   = var.alt_names
  ttl         = var.ttl
  
  # You can add other parameters here if needed
  # format = "pem"
  # exclude_cn_from_sans = true
}