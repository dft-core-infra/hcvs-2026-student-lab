# Participant lab resources — deployed by the participant into the shared lab
# resource group (RG-UCEFDEV-ZUS2-HCVS-LAB), which the organisers created
# during onboarding (together with the shared storage account).
#
# Naming convention (derived from participant_id, e.g. p01):
#   VM          vm-ucefdev-zus2-p01
#   NIC         nic-ucefdev-zus2-p01
#   container   fridge-data-p01   (inside the shared storage account)
#
# No NSG here on purpose: the subnet is private and reachable only through
# Azure Bastion (organisers). Keep it simple for beginners.

locals {
  vm_name        = "vm-ucefdev-zus2-${var.participant_id}"
  nic_name       = "nic-ucefdev-zus2-${var.participant_id}"
  container_name = "fridge-data-${var.participant_id}"
}

# 1. Resources created by the organisers during onboarding — look them up.
data "azurerm_resource_group" "lab" {
  name = var.lab_resource_group_name
}

data "azurerm_subnet" "mine" {
  name                 = "snet-${var.participant_id}"
  virtual_network_name = var.vnet_name
  resource_group_name  = var.platform_resource_group_name
}

data "azurerm_storage_account" "shared" {
  name                = var.storage_account_name
  resource_group_name = data.azurerm_resource_group.lab.name
}

# 2. Your own container in the shared storage account — this is where you
#    upload data/fridges.csv (az CLI step in the lab guide).
resource "azurerm_storage_container" "fridge_data" {
  name                  = local.container_name
  storage_account_name  = data.azurerm_storage_account.shared.name
  container_access_type = "private"
}

# 3. Network interface — no public IP, access is through Azure Bastion only.
resource "azurerm_network_interface" "mine" {
  name                = local.nic_name
  location            = var.location
  resource_group_name = data.azurerm_resource_group.lab.name
  tags                = var.common_tags

  ip_configuration {
    name                          = "ipconfig"
    subnet_id                     = data.azurerm_subnet.mine.id
    private_ip_address_allocation = "Dynamic"
  }
}

# 4. Linux VM — reached through Azure Bastion (Portal → VM → Connect).
resource "azurerm_linux_virtual_machine" "mine" {
  name                = local.vm_name
  location            = var.location
  resource_group_name = data.azurerm_resource_group.lab.name
  tags                = var.common_tags

  admin_username                  = var.admin_username
  disable_password_authentication = true

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.admin_ssh_public_key
  }

  network_interface_ids = [azurerm_network_interface.mine.id]

  size = var.vm_size

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
    disk_size_gb         = 30
  }

  # cloud-init installs check-fridges.sh + fetch-fridges.sh (script embedded
  # inline — no network dependency at boot).
  custom_data = base64gzip(file("../scripts/cloud-init.yaml"))

  # System-assigned identity so the VM can read your container (see below).
  identity {
    type = "SystemAssigned"
  }
}

# 5. Let the VM read the CSV from your container — no storage keys needed.
#    Works because participants have Contributor on the lab resource group.
#    NOTE: azurerm_storage_container.id is a URL, not an ARM ID — build the
#    ARM scope from the storage account ID instead.
resource "azurerm_role_assignment" "vm_blob_reader" {
  scope                = "${data.azurerm_storage_account.shared.id}/blobServices/default/containers/${local.container_name}"
  role_definition_name = "Storage Blob Data Reader"
  principal_id         = azurerm_linux_virtual_machine.mine.identity[0].principal_id
}