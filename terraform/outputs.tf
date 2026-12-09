output "vm_name" {
  description = "Connect to this VM through Azure Bastion in the Portal"
  value       = azurerm_linux_virtual_machine.mine.name
}

output "vm_private_ip" {
  description = "Private IP of your VM"
  value       = azurerm_network_interface.mine.private_ip_address
}

output "storage_container" {
  description = "Your container in the shared storage account — upload fridges.csv here"
  value       = azurerm_storage_container.fridge_data.name
}