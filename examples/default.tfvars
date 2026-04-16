prefix       = "example"
zone         = "hel1"
network_zone = "eu-central"

ssh_public_keys = [
  # Replace with your public SSH key
  "ssh-rsa CHANGEME",
]

machines = {
  "lb" = {
    size  = "cx22"
    image = "debian-12"
  }
  "web" = {
    size  = "cx22"
    image = "debian-12"
  }
}

ingress_whitelist = [
  "0.0.0.0/0"
]

ssh_whitelist = [
  "0.0.0.0/0"
]
