output "master_ips" {
  value = module.nixos.master_ip_addresses
}

output "worker_ips" {
  value = module.nixos.worker_ip_addresses
}
