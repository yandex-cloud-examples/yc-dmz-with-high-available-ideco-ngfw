cloud_id                      = "b1g3cmsignsspgh10pd2rj"
az_name_list                  = ["ru-central1-a", "ru-central1-d"]
security_segment_names        = ["mgmt", "public", "dmz"]
zone1_subnet_prefix_list      = ["192.168.1.0/24", "172.16.1.0/24", "10.160.1.0/24"]
zone2_subnet_prefix_list      = ["192.168.2.0/24", "172.16.2.0/24", "10.160.2.0/24"]
ingress_mode                  = "active_active"
router_healthcheck_port       = 80
router_healthcheck_interval   = 60
public_app_port               = 80
internal_app_port             = 8080
trusted_ip_for_access_jump-vm = ["A.A.A.0/24", "B.B.B.B/32"]
wg_port                       = 51820
wg_client_dns                 = "192.168.1.2, 192.168.2.2"
vm_admin_username             = "vm-admin"
fw_image_family               = "ideco-ideco-ngfw-novum"
fw_admin_username             = "admin"
fw_admin_password             = "ideco"

