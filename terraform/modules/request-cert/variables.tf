variable "pki_int_path" {
  description = "Path to the PKI Intermediate CA (e.g., 'pki_int')"
  type        = string
}
variable "role_name" {
  description = "Name of the PKI role for issuing certificates (e.g., 'issuer')"
  type        = string
}
variable "common_name" {
  description = "Common Name (CN) for the certificate"
  type        = string
}
variable "alt_names" {
  description = "Optional list of Subject Alternative Names (SANs)"
  type        = list(string)
  default     = []
}
variable "ttl" {
  description = "Certificate validity period (e.g., '720h', '8760h')"
  type        = string
}