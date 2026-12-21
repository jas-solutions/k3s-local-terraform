resource "libvirt_network" "k3s_net" {
  name      = "k3s-network"
  mode      = "nat"
  domain    = "k3s.local"
  addresses = ["10.17.3.0/24"]
  dhcp {
    enabled = true
  }
}

resource "libvirt_volume" "ubuntu_base" {
  name   = "ubuntu-24.04-base.qcow2"
  pool   = "default"
  source = "https://cloud-images.ubuntu.com/releases/24.04/release/ubuntu-24.04-server-cloudimg-amd64.img"
}

resource "libvirt_volume" "k3s_server_disk" {
  name           = "k3s-server.qcow2"
  pool           = "default"
  base_volume_id = libvirt_volume.ubuntu_base.id
  size           = 21474836480 # 20 GB
}

resource "libvirt_volume" "k3s_agent_disk" {
  name           = "k3s-agent-${count.index +1}.qcow2"
  pool           = "default"
  base_volume_id = libvirt_volume.ubuntu_base.id
  size           = 21474836480 # 20 GB
  count          = 2
}

resource "libvirt_cloudinit_disk" "server_init" {
  name      = "k3s-server-cloudinit.iso"
  pool      = "default"
  user_data = file("${path.module}/cloud-init-server.yaml")
}

resource "libvirt_domain" "k3s_server" {
  name      = "k3s-server"
  memory    = 4096
  vcpu      = 2
  cloudinit = libvirt_cloudinit_disk.server_init.id

  disk {
    volume_id = libvirt_volume.k3s_server_disk.id
  }

  network_interface {
    network_id     = libvirt_network.k3s_net.id
    wait_for_lease = true
  }
}

resource "libvirt_cloudinit_disk" "agent_init" {
  count = 2
  name  = "k3s-agent-cloudinit-${count.index +1}.iso"
  pool  = "default"
  user_data = templatefile("${path.module}/cloud-init-agent.yaml", {
    server_ip = libvirt_domain.k3s_server.network_interface[0].addresses[0]
    hostname  = "k3s-agent-${count.index +1}"
  })
}

resource "libvirt_domain" "k3s_agent" {
  count     = 2
  name      = "k3s-agent-${count.index +1}"
  memory    = 4096
  vcpu      = 2
  cloudinit = libvirt_cloudinit_disk.agent_init[count.index].id

  disk {
    volume_id = libvirt_volume.k3s_agent_disk[count.index].id
  }

  network_interface {
    network_id     = libvirt_network.k3s_net.id
    wait_for_lease = true
  }
}

output "k3s_server_ip" {
  value = libvirt_domain.k3s_server.network_interface[0].addresses[0]
}

output "k3s_agent_ip" {
  value = [for agent in libvirt_domain.k3s_agent : agent.network_interface[0].addresses[0]]
}