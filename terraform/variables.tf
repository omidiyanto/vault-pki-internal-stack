# --- Input Variables (from Go TUI) ---

variable "company_name" {
  description = "Name of the company, used to derive other names."
  type        = string
}

variable "company_domain" {
  description = "Domain of the company."
  type        = string
}

variable "vault_addr" {
  description = "Vault server URL."
  type        = string
}

variable "vault_token" {
  description = "Token for Vault authentication."
  type        = string
  sensitive   = true
}

# --- Control Switches (from Go TUI) ---

variable "enable_pki" {
  description = "Set to true to run the PKI setup module."
  type        = bool
  default     = false
}
variable "enable_pki_int" {
  description = "Set to true to run the PKI setup module."
  type        = bool
  default     = false
}

variable "enable_k8s_auth" {
  description = "Set to true to run the Kubernetes auth module."
  type        = bool
  default     = false
}

# --- Data Input Variables (from Go TUI) ---

variable "certificates_to_create" {
  description = "A map of certificates to create."
  type = map(object({
    common_name = string
    alt_names   = optional(list(string), [])
    ttl         = optional(string, "8760h")
  }))
  default = {}
}

variable "clusters" {
  description = "List of Kubernetes cluster auth configurations (from JSON)."
  type        = any # We pass this as a JSON string and decode
  default     = []
}