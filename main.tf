provider "yandex" {
  token     = var.yc_token != "" ? var.yc_token : null
  cloud_id  = var.cloud_id != "" ? var.cloud_id : null
  folder_id = var.folder_id != "" ? var.folder_id : null
  zone      = var.zone
}

locals {
  common_labels = merge(
    {
      environment = var.environment
      managed_by  = "terraform"
      project     = var.project_name
    },
    var.labels
  )

  bastion_name = "${var.project_name}-bastion"

  web_instances = {
    for name in var.web_instance_names :
    name => {
      instance_name = "${var.project_name}-${name}"
      page_title    = upper(replace(name, "-", " "))
    }
  }

  ssh_key_metadata = "ubuntu:${trimspace(var.ssh_public_key)}"
}

data "yandex_compute_image" "ubuntu" {
  family = var.image_family
}

resource "yandex_vpc_network" "main" {
  name   = "${var.project_name}-network"
  labels = local.common_labels
}

resource "yandex_vpc_gateway" "egress" {
  name   = "${var.project_name}-egress-gateway"
  labels = local.common_labels

  shared_egress_gateway {}
}

resource "yandex_vpc_route_table" "private" {
  name       = "${var.project_name}-private-rt"
  network_id = yandex_vpc_network.main.id
  labels     = local.common_labels

  static_route {
    destination_prefix = "0.0.0.0/0"
    gateway_id         = yandex_vpc_gateway.egress.id
  }
}

resource "yandex_vpc_subnet" "public" {
  name           = "${var.project_name}-public-${var.zone}"
  zone           = var.zone
  network_id     = yandex_vpc_network.main.id
  v4_cidr_blocks = [var.public_subnet_cidr]
  labels         = local.common_labels
}

resource "yandex_vpc_subnet" "private" {
  name           = "${var.project_name}-private-${var.zone}"
  zone           = var.zone
  network_id     = yandex_vpc_network.main.id
  v4_cidr_blocks = [var.private_subnet_cidr]
  route_table_id = yandex_vpc_route_table.private.id
  labels         = local.common_labels
}

resource "yandex_vpc_security_group" "bastion" {
  name        = "${var.project_name}-bastion-sg"
  description = "Access rules for bastion host"
  network_id  = yandex_vpc_network.main.id
  labels      = local.common_labels

  ingress {
    description    = "SSH access to bastion"
    protocol       = "TCP"
    v4_cidr_blocks = var.allowed_ssh_cidrs
    port           = 22
  }

  egress {
    description    = "Allow all outbound traffic"
    protocol       = "ANY"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "yandex_vpc_security_group" "web" {
  name        = "${var.project_name}-web-sg"
  description = "Access rules for web servers"
  network_id  = yandex_vpc_network.main.id
  labels      = local.common_labels

  ingress {
    description    = "HTTP from internet"
    protocol       = "TCP"
    v4_cidr_blocks = var.allowed_http_cidrs
    port           = 80
  }

  ingress {
    description       = "SSH from bastion"
    protocol          = "TCP"
    security_group_id = yandex_vpc_security_group.bastion.id
    port              = 22
  }

  egress {
    description    = "Allow all outbound traffic"
    protocol       = "ANY"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "yandex_compute_instance" "bastion" {
  name        = local.bastion_name
  hostname    = local.bastion_name
  zone        = var.zone
  platform_id = var.platform_id

  labels = merge(local.common_labels, { role = "bastion" })

  resources {
    cores         = var.bastion_cores
    memory        = var.bastion_memory_gb
    core_fraction = var.instance_core_fraction
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.id
      size     = var.boot_disk_size_gb
      type     = var.boot_disk_type
    }
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.public.id
    nat                = true
    security_group_ids = [yandex_vpc_security_group.bastion.id]
  }

  metadata = {
    ssh-keys           = local.ssh_key_metadata
    user-data          = templatefile("${path.module}/cloud-init/bastion.yaml.tftpl", { project_name = var.project_name })
    serial-port-enable = 1
  }

  scheduling_policy {
    preemptible = var.preemptible
  }
}

resource "yandex_compute_instance" "web" {
  for_each    = local.web_instances
  name        = each.value.instance_name
  hostname    = each.value.instance_name
  zone        = var.zone
  platform_id = var.platform_id

  labels = merge(local.common_labels, { role = "web" })

  resources {
    cores         = var.web_cores
    memory        = var.web_memory_gb
    core_fraction = var.instance_core_fraction
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.id
      size     = var.boot_disk_size_gb
      type     = var.boot_disk_type
    }
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.private.id
    nat                = var.web_public_ip
    security_group_ids = [yandex_vpc_security_group.web.id]
  }

  metadata = {
    ssh-keys = local.ssh_key_metadata
    user-data = templatefile("${path.module}/cloud-init/web.yaml.tftpl", {
      server_name = each.value.instance_name
      page_title  = each.value.page_title
    })
    serial-port-enable = 1
  }

  scheduling_policy {
    preemptible = var.preemptible
  }
}
