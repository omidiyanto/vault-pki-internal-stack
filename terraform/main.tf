# Use locals to derive all names from a single company_name variable
locals {
  # Create a URL-friendly slug from the company name (e.g., "OMI Corp" -> "omi-corp")
  company_name_slug = lower(replace(var.company_name, " ", "-"))

  # --- Derived PKI Names ---
  pki_path               = "pki"
  pki_int_path           = "pki_int"
  root_ca_description    = "${var.company_name} PKI ROOT CA"
  int_ca_description     = "${var.company_name} PKI INTERMEDIATE CA"
  root_cert_name         = "${var.company_domain}"
  intermediate_cert_name = "${var.company_domain}"
  root_ca_common_name    = "${var.company_name} Root Certificate Authority"
  int_ca_common_name     = "${var.company_name} Intermediate Certificate Authority"
  issuer_role_name       = "issuer"
  
  # --- Derived Policy Names ---
  pki_admin_policy_name  = "pki-policy"
  cert_issuer_policy_name = "cert-issuer"
  
  # --- Derived K8s Names ---
  k8s_auth_role_name = "cert-manager"
}

# --- MODULE A: PKI Root CA ---
module "pki" {
  count  = var.enable_pki ? 1 : 0
  source = "./modules/pki"
  vault_addr          = var.vault_addr
  root_ca_common_name = local.root_ca_common_name
  pki_path            = local.pki_path
  root_ca_description = local.root_ca_description
  root_cert_name      = local.root_cert_name
  root_cert_ttl       = 630720000 # 20 years
  server_cert_ttl     = 157680000 # 5 years
  key_type            = "rsa"
  key_bits            = 4096
  pki_policy_name     = local.pki_admin_policy_name
}

# --- MODULE B: PKI Intermediate CA ---
module "pki_int" {
  count  = var.enable_pki_int ? 1 : 0
  source = "./modules/pki_int"
  pki_int_path         = local.pki_int_path
  int_ca_description   = local.int_ca_description
  int_ca_common_name   = local.int_ca_common_name
  intermediate_cert_name = local.intermediate_cert_name
  role_name            = local.issuer_role_name
  int_cert_ttl         = 315360000 # 10 years
  server_cert_ttl      = 157680000 # 5 years
  server_cert_max_ttl  = 157680000 # 5 years
  key_type             = "rsa"
  key_bits             = 4096
  cert_issuer_policy_name = local.cert_issuer_policy_name
  root_pki_backend     = local.pki_path
  root_issuer_ref      = module.pki[0].root_issuer_id
  depends_on           = [module.pki]
}

# --- MODULE C: Kubernetes Auth Setup ---
module "k8s_auth" {
  count  = var.enable_k8s_auth ? 1 : 0
  source = "./modules/k8s-auth"
  clusters                = var.clusters
  k8s_auth_role_name      = local.k8s_auth_role_name
  cert_issuer_policy_name = module.pki_int[0].cert_issuer_policy_name
  depends_on = [module.pki_int]
}

# --- MODULE D: Leaf Certificate Request ---
module "request_cert" {
  for_each = var.certificates_to_create
  source   = "./modules/request-cert"
  pki_int_path = local.pki_int_path
  role_name    = local.issuer_role_name
  common_name  = each.value.common_name
  alt_names    = each.value.alt_names
  ttl          = each.value.ttl
  depends_on   = [module.pki_int]
}