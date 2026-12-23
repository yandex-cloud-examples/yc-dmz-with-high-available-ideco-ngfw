output "path_for_private_ssh_key" {
  value = "./pt_key.pem"
}

output "fw-1_ip_address" {
  value = yandex_compute_instance.fw-1.network_interface.0.ip_address
}

output "fw-2_ip_address" {
  value = yandex_compute_instance.fw-2.network_interface.0.ip_address
}

output "jump-vm_public_ip_address_jump-vm" {
  value = yandex_vpc_address.public-ip-jump-vm.external_ipv4_address.0.address
}

output "jump-vm_path_for_WireGuard_client_config" {
  value = "./jump-vm-wg.conf"
}

output "fw-alb_public_ip_address" {
  value = yandex_vpc_address.public-ip-fw-alb.external_ipv4_address.0.address
}

output "dmz-web-server-nlb_ip_address" {
  value = cidrhost(var.zone1_subnet_prefix_list[2], 100)
}