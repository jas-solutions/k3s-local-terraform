# outputs.tf
output "k3s_server_ip" {
  value = libvirt_domain.k3s_server.network_interface[0].addresses[0]
}

output "k3s_agent_ip" {
  value = [for agent in libvirt_domain.k3s_agent : agent.network_interface[0].addresses[0]]
}