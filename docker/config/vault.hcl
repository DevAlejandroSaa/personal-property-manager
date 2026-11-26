ui = true

api_addr = "http://ppm-vault:8200"
cluster_addr = "https://ppm-vault:8201"

storage "raft" {
  path    = "/vault/data"
  node_id = "ppm-vault"
}

listener "tcp" {
  address         = "0.0.0.0:8200"
  cluster_address = "0.0.0.0:8201"
  tls_disable     = true
}