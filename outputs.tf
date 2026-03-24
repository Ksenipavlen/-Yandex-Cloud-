output "bastion_public_ip" {
  description = "Public IP address of the bastion host."
  value       = yandex_compute_instance.bastion.network_interface[0].nat_ip_address
}

output "bastion_private_ip" {
  description = "Private IP address of the bastion host."
  value       = yandex_compute_instance.bastion.network_interface[0].ip_address
}

output "web_private_ips" {
  description = "Private IP addresses of the web servers."
  value = {
    for name, vm in yandex_compute_instance.web :
    name => vm.network_interface[0].ip_address
  }
}

output "web_private_urls" {
  description = "Private HTTP endpoints of the web servers."
  value = {
    for name, vm in yandex_compute_instance.web :
    name => "http://${vm.network_interface[0].ip_address}"
  }
}

output "web_public_ips" {
  description = "Public IP addresses of the web servers."
  value = {
    for name, vm in yandex_compute_instance.web :
    name => vm.network_interface[0].nat_ip_address
  }
}

output "web_public_urls" {
  description = "Public HTTP endpoints of the web servers."
  value = {
    for name, vm in yandex_compute_instance.web :
    name => "http://${vm.network_interface[0].nat_ip_address}"
  }
}

output "ssh_to_bastion" {
  description = "SSH command for connecting to the bastion host."
  value       = "ssh ubuntu@${yandex_compute_instance.bastion.network_interface[0].nat_ip_address}"
}

output "ssh_to_web_through_bastion" {
  description = "SSH commands for connecting to web servers through the bastion host."
  value = {
    for name, vm in yandex_compute_instance.web :
    name => "ssh -J ubuntu@${yandex_compute_instance.bastion.network_interface[0].nat_ip_address} ubuntu@${vm.network_interface[0].ip_address}"
  }
}
