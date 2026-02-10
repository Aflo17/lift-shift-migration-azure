variable "location" {
  description = "Azure region for all resources"
  type        = string
  default     = "eastus"
}

variable "project_name" {
  description = "Prefix used for resource naming"
  type        = string
  default     = "liftshift"
}

variable "allowed_ssh_ip" {
  description = "Your public IP in CIDR format (example: 1.2.3.4/32). Used to lock down SSH to the jumpbox."
  type        = string
}

variable "subscription_id" {
  description = "Azure subscription ID Terraform will deploy into"
  type        = string
}

variable "admin_username" {
  description = "Admin username for Linux VMs"
  type        = string
  default     = "azureuser"
}

variable "ssh_public_key_path" {
  description = "Path to your SSH public key (example: C:/Users/you/.ssh/id_rsa.pub)"
  type        = string
}
