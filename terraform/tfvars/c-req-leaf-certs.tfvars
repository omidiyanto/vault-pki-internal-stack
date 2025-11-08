enable_pki=true
enable_pki_int=true
certificates_to_create = {
  "vault" = {
    common_name = "vault.omidiyanto.org"
    alt_names   = ["vault.omidiyanto.org","192.168.0.220"]
    ttl         = "26280h" 
  }
}