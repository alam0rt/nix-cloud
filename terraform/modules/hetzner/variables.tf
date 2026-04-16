variable "zone" {
  description = "Hetzner location (e.g. ash, hel1, fsn1)"
  type        = string
}

variable "network_zone" {
  description = "Hetzner network zone"
  type        = string
  default     = "eu-central"
}

variable "prefix" {
  description = "Prefix for resource names"
  type        = string
  default     = "default"
}

variable "machines" {
  description = "Servers to provision"
  type = map(object({
    size  = string
    image = string
  }))
}

variable "ssh_public_keys" {
  description = "Public SSH keys injected into VMs via cloud-init"
  type        = list(string)
}

variable "ssh_whitelist" {
  description = "CIDR ranges allowed SSH access"
  type        = list(string)
}

variable "ingress_whitelist" {
  description = "CIDR ranges allowed HTTP/HTTPS access"
  type        = list(string)
}

variable "private_network_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "private_subnet_cidr" {
  type    = string
  default = "10.0.10.0/24"
}
