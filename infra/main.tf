terraform {
  required_providers {
    incus = {
      source = "lxc/incus"
      version = "1.1.1"
    }
  }
}

provider "incus" {
}

data "incus_storage_pool" "pool1" {
  name = "default"
}

resource "incus_project" "project1" {
  name = "pinguino-testa-dura"
  force_destroy = true
}

resource "incus_storage_volume" "volume1" {
  name = "volume1"
  project = resource.incus_project.project1.name
  pool = data.incus_storage_pool.pool1.name
  content_type = "block"
}

resource "incus_storage_volume" "volume2" {
  name = "volume2"
  project = resource.incus_project.project1.name
  pool = data.incus_storage_pool.pool1.name
  content_type = "block"
}

resource "incus_network" "network1" {
  name = "network1"
  project = resource.incus_project.project1.name

  config = {
    "ipv4.address"  = "10.150.19.1/24"
    "ipv4.dhcp"     = true
    "ipv4.nat"      = true
    "ipv4.firewall" = false
    "ipv6.address"  = "fd42:474b:622d:259d::1/64"
    "ipv6.firewall" = true
    "ipv6.nat"      = true
    "ipv6.firewall" = false
  }
}

resource "incus_instance" "instance1" {
  name  = "instance1"
  project = resource.incus_project.project1.name
  type    = "virtual-machine"

  wait_for {
    type = "ipv4"
  }

  config = {
    "boot.autostart" = true
    "limits.cpu"     = 2
  }

  device {
    name = "root"
    type = "disk"

    properties = {
      path = "/"
      pool = data.incus_storage_pool.pool1.name
    }
  }

  device {
    name = "boot"
    type = "disk"

    properties = {
      source = "/home/frafra/Progetti/pinguino-testa-dura/infra/fcos/fedora-coreos-custom.iso"
      readonly = "true"
      "boot.priority" = "10"
    }
  }

  device {
    name = "volume1"
    type = "disk"

    properties = {
      source = incus_storage_volume.volume1.name
      pool   = data.incus_storage_pool.pool1.name
    }
  }

  device {
    name = "volume2"
    type = "disk"

    properties = {
      source = incus_storage_volume.volume2.name
      pool   = data.incus_storage_pool.pool1.name
    }
  }

  device {
    name = "eth0"
    type = "nic"

    properties = {
      nictype = "bridged"
      parent  = incus_network.network1.name
    }
  }
}

output "ipv4_address" {
    value = resource.incus_instance.instance1.ipv4_address
}