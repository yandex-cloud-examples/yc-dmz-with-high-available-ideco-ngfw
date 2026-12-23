data "yandex_compute_image" "fw_image" {
  family = var.fw_image_family
}

locals {
  // fw-1 interfaces
  fw_1_interfaces = flatten([[{
    // mgmt fw-1 interface
    index              = 0
    subnet_id          = yandex_vpc_subnet.zone1-subnet[0].id
    ip_address         = "${cidrhost(var.zone1_subnet_prefix_list[0], 10)}"
    nat                = false
    nat_ip_address     = null
    security_group_ids = [yandex_vpc_security_group.mgmt-sg.id]
    }], [{
    // public fw-1 interface
    index              = 1
    subnet_id          = yandex_vpc_subnet.zone1-subnet[1].id
    ip_address         = "${cidrhost(var.zone1_subnet_prefix_list[1], 10)}"
    nat                = true
    nat_ip_address     = yandex_vpc_address.public-ip-fw-1.external_ipv4_address.0.address
    security_group_ids = [yandex_vpc_security_group.public-fw-sg.id]
    }],
    [
      // dmz and ohter fw-1 interfaces
      for i in range(length(var.security_segment_names) - 2) : {
        index              = i + 2
        subnet_id          = yandex_vpc_subnet.zone1-subnet[i + 2].id
        ip_address         = "${cidrhost(var.zone1_subnet_prefix_list[i + 2], 10)}"
        nat                = false
        nat_ip_address     = null
        security_group_ids = [yandex_vpc_security_group.segment-sg[i].id]
      }
  ]])

  // fw-2 interfaces
  fw_2_interfaces = flatten([[{
    // mgmt fw-2 interface
    index              = 0
    subnet_id          = yandex_vpc_subnet.zone2-subnet[0].id
    ip_address         = "${cidrhost(var.zone2_subnet_prefix_list[0], 10)}"
    nat                = false
    nat_ip_address     = null
    security_group_ids = [yandex_vpc_security_group.mgmt-sg.id]
    }], [{
    // public fw-2 interface
    index              = 1
    subnet_id          = yandex_vpc_subnet.zone2-subnet[1].id
    ip_address         = "${cidrhost(var.zone2_subnet_prefix_list[1], 10)}"
    nat                = true
    nat_ip_address     = yandex_vpc_address.public-ip-fw-2.external_ipv4_address.0.address
    security_group_ids = [yandex_vpc_security_group.public-fw-sg.id]
    }],
    [
      // dmz and ohter fw-2 interfaces
      for i in range(length(var.security_segment_names) - 2) : {
        index              = i + 2
        subnet_id          = yandex_vpc_subnet.zone2-subnet[i + 2].id
        ip_address         = "${cidrhost(var.zone2_subnet_prefix_list[i + 2], 10)}"
        nat                = false
        nat_ip_address     = null
        security_group_ids = [yandex_vpc_security_group.segment-sg[i].id]
      }
  ]])
}

// Create FW-1
resource "yandex_compute_instance" "fw-1" {
  folder_id                 = yandex_resourcemanager_folder.folder[0].id
  name                      = "fw-1"
  zone                      = var.az_name_list[0]
  hostname                  = "fw-1"
  platform_id               = "standard-v4a"
  allow_stopping_for_update = true

  resources {
    cores  = 4
    memory = 16
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.fw_image.id
      type     = "network-ssd"
      size     = 200
    }
  }

  dynamic "network_interface" {
    for_each = local.fw_1_interfaces
    content {
      index              = network_interface.value.index
      subnet_id          = network_interface.value.subnet_id
      ip_address         = network_interface.value.ip_address
      nat                = network_interface.value.nat
      nat_ip_address     = network_interface.value.nat_ip_address
      security_group_ids = network_interface.value.security_group_ids
    }
  }

  metadata = {
    serial-port-enable = 1
    user-data          = <<EOF
{
    "yandex_cloud_network": {
        "${yandex_vpc_subnet.zone1-subnet[0].id}": {
            "addresses": [
                "${cidrhost(var.zone1_subnet_prefix_list[0], 10)}/24"
            ],
            "dns": [],
            "enable_dhcp": false,
            "type": "lan"
        },
        "${yandex_vpc_subnet.zone1-subnet[1].id}": {
            "addresses": [],
            "dns": [],
            "enable_dhcp": true,
            "type": "wan"
        },
        "${yandex_vpc_subnet.zone1-subnet[2].id}": {
            "addresses": [
                "${cidrhost(var.zone1_subnet_prefix_list[2], 10)}/24"
            ],
            "dns": [],
            "enable_dhcp": false,
            "type": "lan"
        }
    },
    "system_admin_access": {
        "local_ssh_access": true,
        "remote_ssh_access": false,
        "remote_web_access": false
    },
    "admins": [
        {
            "login": "${var.fw_admin_username}",
            "name": "${var.fw_admin_username}",
            "password": "${var.fw_admin_password}"
        }
    ]
}
EOF 
  }

  lifecycle {
    ignore_changes = [
      boot_disk
    ]
  }
}

// Create FW-2
resource "yandex_compute_instance" "fw-2" {
  folder_id                 = yandex_resourcemanager_folder.folder[0].id
  name                      = "fw-2"
  zone                      = var.az_name_list[1]
  hostname                  = "fw-2"
  platform_id               = "standard-v4a"
  allow_stopping_for_update = true

  resources {
    cores  = 4
    memory = 16
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.fw_image.id
      type     = "network-ssd"
      size     = 200
    }
  }

  dynamic "network_interface" {
    for_each = local.fw_2_interfaces
    content {
      index              = network_interface.value.index
      subnet_id          = network_interface.value.subnet_id
      ip_address         = network_interface.value.ip_address
      nat                = network_interface.value.nat
      nat_ip_address     = network_interface.value.nat_ip_address
      security_group_ids = network_interface.value.security_group_ids
    }
  }

  metadata = {
    serial-port-enable = 1
    user-data          = <<EOF
{
    "system_admin_access": {
        "local_ssh_access": true,
        "remote_ssh_access": false,
        "remote_web_access": false
    },
    "admins": [
        {
            "login": "admin",
            "name": "admin",
            "password": "${var.fw_admin_password}"
        }
    ]
}
EOF 
  }

  lifecycle {
    ignore_changes = [
      boot_disk
    ]
  }
}
