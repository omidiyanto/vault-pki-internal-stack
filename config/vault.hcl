ui = true
disable_mlock = true

listener "tcp" {
  address = "[::]:8200"
  tls_cert_file = "/vault/tls/tls.crt"
  tls_key_file = "/vault/tls/tls.key"
}

storage "file" {
  path = "/vault/data"
}