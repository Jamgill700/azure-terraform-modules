#--------------------------------
# Variables
#--------------------------------

variable "location" {
  description = "The location/region where the virtual machine will be created."
  type        = string
}

variable "resource_group_name" {
  description = "The name of the resource group in which the resources will be created."
  type        = string
}

variable "name" {
  description = "The name of the User Assigned Managed Identity."
  type        = string

  validation {
    condition     = length(var.name) <= 24
    error_message = <<ERROR_MSG
    The name of the User Assigned Managed Identity must be less than or equal to 24 characters.
    This is for VM and VMSS naming convention and to avoid issues with Azure resource naming limits.
    ERROR_MSG
  }
}

variable "isolation_scope" {
  description = "The isolation scope of the User Assigned Managed Identity. The only possible value is Regional"
  type        = string
  default     = "Regional"
}

variable "tags" {
  description = "A mapping of tags to assign to the resource."
  type        = map(string)
  default     = {}
}