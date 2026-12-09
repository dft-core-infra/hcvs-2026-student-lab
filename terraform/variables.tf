variable "subscription_id" {
  description = "Azure subscription for the lab (same for all participants — organisers hand it out)"
  type        = string
  default     = "eb201104-508f-440f-8c8c-2b1932127434"
}

variable "participant_id" {
  description = "Your participant id (e.g. p01) — used in resource names. Ask your facilitator."
  type        = string

  validation {
    condition     = can(regex("^p[0-9]{2}$", var.participant_id))
    error_message = "participant_id must look like p01, p02, ... (two digits)."
  }
}

variable "location" {
  description = "Azure region — must match the region your facilitator assigned"
  type        = string
  default     = "eastus2"
}

variable "vm_size" {
  description = "VM size — keep it small and free-tier friendly"
  type        = string
  default     = "Standard_B1s"
}

variable "admin_username" {
  description = "VM administrator username"
  type        = string
  default     = "azureuser"
}

variable "admin_ssh_public_key" {
  description = "SSH public key for Bastion access (generate with: ssh-keygen -t ed25519)"
  type        = string
  sensitive   = true
}

variable "lab_resource_group_name" {
  description = "Shared lab resource group (created by the organisers)"
  type        = string
  default     = "RG-UCEFDEV-ZUS2-HCVS-LAB"
}

variable "platform_resource_group_name" {
  description = "Platform resource group holding the VNet and subnets (created by the organisers)"
  type        = string
  default     = "RG-UCEFDEV-ZUS2-HCVS-PLATFORM"
}

variable "vnet_name" {
  description = "Platform VNet name (created by the organisers)"
  type        = string
  default     = "VN-UCEFDEV-ZUS2-HCVS"
}

variable "storage_account_name" {
  description = "Shared storage account name (created by the organisers)"
  type        = string
  default     = "saucefdevzus2lab"
}

variable "common_tags" {
  description = "Tags applied to your resources"
  type        = map(string)
  default = {
    env     = "lab"
    owner   = "smadrigal@unicef.org"
    project = "hcvs2026"
  }
}