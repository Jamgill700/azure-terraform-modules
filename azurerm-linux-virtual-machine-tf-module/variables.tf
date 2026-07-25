#--------------------------------
# Variables
#--------------------------------

variable "location" {
  description = "(Required) The location/region where the virtual machine will be created."
  type        = string
}

variable "resource_group_name" {
  description = "(Required) The name of the resource group in which the resources will be created."
  type        = string
}

#--------------------------------
# Virtual NIC Variables
#--------------------------------

variable "ip_configuration" {
  description = <<DESCRIPTION
  "(Required) The IP configuration for the network interface."
  `name` is the name of the IP configuration.
  `subnet_id` is the ID of the subnet to which the NIC will be connected. 
  `private_ip_address_allocation` specifies how the private IP address is allocated (e.g., Static or Dynamic).
  `private_ip_address` is the private IP address to assign (optional, default is null).
  `public_ip_address_id` is the ID of the public IP address to associate with the NIC (optional, default is null).
  `primary` indicates whether this is the primary NIC for the virtual machine (optional, default is false).
  DESCRIPTION
  type = list(object({
    name                          = string
    subnet_id                     = string
    private_ip_address_allocation = string
    private_ip_address            = optional(string, null) # Default is null
    public_ip_address_id          = optional(string, null) # Default is null
    primary                       = optional(bool, false)  # Default is false
  }))

  validation {
    condition = alltrue([
      length(var.ip_configuration) > 0,
      alltrue([for config in var.ip_configuration : (
        length(config.name) > 0 &&
        length(config.subnet_id) > 0 &&
        contains(["Static", "Dynamic"], config.private_ip_address_allocation)
      )])
    ])
    error_message = "ip_configuration must contain at least one valid configuration with non-empty name and subnet_id, and a valid private_ip_address_allocation."
  }
}


#--------------------------------
# Virtual Machine Variables
#--------------------------------
variable "additional_capabilities" {
  description = <<DESCRIPTION
  (Optional) Additional capabilities for the virtual machine.
  `ultra_ssd_enabled` indicates whether ultra SSD support is enabled (default is false).
  `hibernation_enabled` indicates whether hibernation is enabled (default is false).
  DESCRIPTION
  type = object({
    ultra_ssd_enabled   = optional(bool, false) # Default is false
    hibernation_enabled = optional(bool, false) # Default is false
  })
  default = {}
}

variable "admin_username" {
  description = <<DESCRIPTION
  (Required) The username for the virtual machine administrator.
  The username must be between 1 and 32 characters in length.
  It can contain alphanumeric characters, underscores (_), and hyphens (-).
  It must start with an alphanumeric character and cannot end with a hyphen.
  The username cannot contain special characters or spaces.
  If `disable_password_authentication` is true, this username will be used for SSH key authentication.
  DESCRIPTION
  type        = string

  validation {
    condition = alltrue([
      length(var.admin_username) > 0,
      length(var.admin_username) <= 32,
      can(regex("^[a-zA-Z0-9][a-zA-Z0-9_-]{0,30}[a-zA-Z0-9]$", var.admin_username))
    ])
    error_message = "The admin_username must be between 1 and 32 characters in length."
  }
}

variable "admin_password" {
  description = "(Required) The password for the virtual machine administrator."
  type        = string
  sensitive   = true
}

variable "admin_ssh_keys" {
  description = <<DESCRIPTION
  (Optional) A list of SSH keys for the virtual machine administrator.
  `username` is the username for the SSH key.
  `public_key` is the public key content.
  If `disable_password_authentication` is true, this must be provided.
  DESCRIPTION
  type = list(object({
    username   = string
    public_key = string
  }))
  default = []
}

variable "allow_extension_operations" {
  description = "(Optional) Whether to allow extension operations on the virtual machine."
  type        = bool
  default     = true
}

variable "availability_set_id" {
  description = "(Optional) The ID of the availability set to which the virtual machine belongs."
  type        = string
  default     = null
}

variable "boot_diagnostics" {
  description = <<DESCRIPTION
  (Optional) Configuration for boot diagnostics.
  `storage_uri` is the URI of the storage account where boot diagnostics logs will be stored.
  If not provided, boot diagnostics will be disabled.
  If `storage_uri` is null, it will use the default storage account for the resource group.
  DESCRIPTION
  type = object({
    storage_uri = optional(string, null) # Default is null
  })
  default = {}
}

variable "computer_name" {
  description = "(Optional) The computer name for the virtual machine."
  type        = string
  default     = null

  validation {
    condition = (
      length(var.computer_name) >= 1 &&
      length(var.computer_name) <= 64 &&
      can(regex("^[a-zA-Z0-9]([-a-zA-Z0-9]*[a-zA-Z0-9])?$", var.computer_name)) &&
      !can(regex("^\\d+\\.\\d+\\.\\d+\\.\\d+$", var.computer_name)) // prevent IP-like names
    )
    error_message = <<EOT
The computer_name must:
- Be 1 to 64 characters long
- Only contain letters, numbers, and hyphens
- Not start or end with a hyphen
- Not be an IP address format
- Not contain special characters or spaces
EOT
  }
}

variable "custom_data" {
  description = "(Optional) Custom data to be passed to the virtual machine."
  type        = string
  default     = null
}

variable "disable_password_authentication" {
  description = <<DESCRIPTION
  (Optional) Whether to disable password authentication for the virtual machine.
  If true, the `admin_ssh_keys` must be provided for authentication.
  If false, the `admin_password` must be provided.
  If not specified, the default is false, allowing password authentication.
  DESCRIPTION
  type        = bool
  default     = false
}

variable "disk_controller_type" {
  description = "(Optional) The disk controller type for the virtual machine."
  type        = string
  default     = null

  validation {
    condition     = var.disk_controller_type == null || contains(["SCSI", "NVMe"], var.disk_controller_type)
    error_message = "disk_controller_type must be either 'SCSI' or 'NVMe'."
  }
}

variable "encryption_at_host_enabled" {
  description = "(Optional) Whether encryption at host is enabled for the virtual machine."
  type        = bool
  default     = false
}

variable "extensions_time_budget" {
  description = "(Optional) The time budget for extensions to complete."
  type        = string
  default     = null
}

variable "gallery_application" {
  description = <<DESCRIPTION
  (Optional) The configuration for the gallery application to be used for the virtual machine.
  `version_id` is the version ID of the gallery application.
  `automatic_upgrade_enabled` indicates whether automatic upgrade is enabled (default is false).
  `configuration_blob_uri` is the URI of the configuration blob (default is null).
  `order` is the order of the gallery application (default is 0).
  `tag` is an optional tag for the gallery application (default is null).
  `treat_failure_as_deployment_failure_enabled` indicates whether to treat failure as deployment failure (default is false).
  DESCRIPTION
  type = object({
    version_id                                  = string
    automatic_upgrade_enabled                   = optional(bool, false)  # Default is false
    configuration_blob_uri                      = optional(string, null) # Default is null
    order                                       = optional(number, 0)    # Default is 0
    tag                                         = optional(string, null) # Default is null
    treat_failure_as_deployment_failure_enabled = optional(bool, false)  # Default is false
  })
  default = null

  validation {
    condition = alltrue([
      var.gallery_application == null || (
        length(var.gallery_application.version_id) > 0 &&
        can(regex("^[a-zA-Z0-9-]+$", var.gallery_application.version_id)) &&
        can(regex("^[a-zA-Z0-9-]+$", var.gallery_application.configuration_blob_uri))
      )
    ])
    error_message = "gallery_application must have a valid version_id and configuration_blob_uri."
  }
}

variable "identity" {
  description = <<DESCRIPTION
  (Optional) The identity configuration for the virtual machine.
  `type` specifies the type of identity (e.g., SystemAssigned, UserAssigned).
  `identity_ids` is a list of user-assigned identity IDs (if applicable).
  DESCRIPTION
  type = object({
    type         = string
    identity_ids = optional(list(string), [])
  })
  default = null

  validation {
    condition = var.identity == null || (
      contains(["SystemAssigned", "UserAssigned", "SystemAssigned, UserAssigned"], var.identity.type) &&
      (var.identity.type != "UserAssigned" || length(var.identity.identity_ids) > 0)
    )
    error_message = "identity must have a valid type and, if UserAssigned, must include at least one identity_id."
  }
}

variable "license_type" {
  description = "(Optional) The license type for the virtual machine."
  type        = string
  default     = null

  validation {
    condition     = var.license_type == null || contains(["RHEL_BYOS", "RHEL_BASE", "RHEL_EUS", "RHEL_SAPAPPS", "RHEL_SAPHA", "RHEL_BASESAPAPPS", "RHEL_BASESAPHA", "SLES_BYOS", "SLES_SAP", "SLES_HPC", "UBUNTU_PRO"], var.license_type)
    error_message = "license_type must be one of 'RHEL_BYOS', 'RHEL_BASE', 'RHEL_EUS', 'RHEL_SAPAPPS', 'RHEL_SAPHA', 'RHEL_BASESAPAPPS', 'RHEL_BASESAPHA', 'SLES_BYOS', 'SLES_SAP', 'SLES_HPC', or 'UBUNTU_PRO'."
  }
}

variable "name" {
  description = "(Optional) The name of the virtual machine. If not provided, a random name will be generated."
  type        = string
  default     = null

  validation {
    condition = var.name == null || (
      length(var.name) > 0 &&
      length(var.name) <= 64 &&
      can(regex("^[a-zA-Z0-9]([-a-zA-Z0-9]*[a-zA-Z0-9])?$", var.name)) &&
      !can(regex("^\\d+\\.\\d+\\.\\d+\\.\\d+$", var.name)) // prevent IP-like names
    )
    error_message = <<EOT
    The name must:
    - Be between 1 and 64 characters in length
    - Only contain letters, numbers, and hyphens
    - Not start or end with a hyphen
    - Not be an IP address format
    EOT
  }
}

variable "network_interface_ids" {
  description = "(Optional) A list of network interface IDs to attach to the virtual machine."
  type        = list(string)
  default     = []
}

variable "os_disk" {
  description = <<DESCRIPTION
  (Optional) The OS disk configuration for the virtual machine.
  `caching` specifies the caching type for the OS disk (e.g., None, ReadOnly, ReadWrite).
  `storage_account_type` specifies the type of storage account for the OS disk (e.g., Standard_LRS, Premium_LRS).
  `disk_size_gb` is the size of the OS disk in GB (default is 30 GB).
  `disk_encryption_set_id` is the ID of the disk encryption set (default is null).
  `name` is the name of the OS disk (default is null).
  `secure_vm_disk_encryption_set_id` is the ID of the secure VM disk encryption set (default is null).
  `security_encryption_type` specifies the security encryption type (default is null).
  `write_accelerator_enabled` indicates whether write accelerator is enabled (default is false).
  `diff_disk_settings` is a list of objects specifying the settings for differencing disks.
  Each object contains `option` (e.g., Local, CacheDisk) and `placement` (e.g., CacheDisk, Local) properties.
  If `diff_disk_settings` is not provided, it defaults to an empty list.
  If `disk_encryption_set_id` is not provided, it defaults to null.
  If `secure_vm_disk_encryption_set_id` is not provided, it defaults to null.
  DESCRIPTION
  type = object({
    caching                          = string
    storage_account_type             = string
    disk_size_gb                     = optional(number, 30)   # Default size is 30 GB
    disk_encryption_set_id           = optional(string, null) # Default is null
    name                             = optional(string, null) # Default is null
    secure_vm_disk_encryption_set_id = optional(string, null) # Default is null
    security_encryption_type         = optional(string, null)
    write_accelerator_enabled        = optional(bool, false) # Default is false
    diff_disk_settings = optional(list(object({
      option    = string
      placement = string
    })), []) # Default is an empty list
  })

  validation {
    condition = alltrue([
      length(var.os_disk.caching) > 0,
      length(var.os_disk.storage_account_type) > 0,
      var.os_disk.disk_size_gb >= 30, # Minimum size is 30 GB
      var.os_disk.diff_disk_settings == null || alltrue([for setting in var.os_disk.diff_disk_settings : (
        length(setting.option) > 0 && length(setting.placement) > 0
      )])
    ])
    error_message = "os_disk must have valid caching, storage_account_type, and disk_size_gb (minimum 30 GB)."
  }
}

variable "patch_assessment_mode" {
  description = "(Optional) The patch assessment mode for the virtual machine."
  type        = string
  default     = "ImageDefault"

  validation {
    condition     = contains(["ImageDefault", "AutomaticByPlatform"], var.patch_assessment_mode)
    error_message = "patch_assessment_mode must be one of 'ImageDefault', 'AutomaticByPlatform'."
  }
}

variable "patch_mode" {
  description = "(Optional) The patch mode for the virtual machine. If not provided, the default mode is used."
  type        = string
  default     = "ImageDefault"

  validation {
    condition     = contains(["ImageDefault", "AutomaticByPlatform"], var.patch_mode)
    error_message = "patch_mode must be one of 'ImageDefault', 'AutomaticByPlatform'."
  }
}

variable "platform_fault_domain" {
  description = <<DESCRIPTION
  (Optional) The platform fault domain for the virtual machine. Required if the virtual machine is part of an availability set.
  -1 indicates automatic assignment by Azure
  Valid values are 0, 1, 2, or 3 for manual assignment.
  If not specified, the default is -1 (automatic).
  DESCRIPTION
  type        = number
  default     = null
  validation {
    condition     = var.platform_fault_domain == -1 || (var.platform_fault_domain >= 0 && var.platform_fault_domain <= 3)
    error_message = "platform_fault_domain must be -1 (automatic) or a number between 0 and 3."
  }
}

variable "provision_vm_agent" {
  description = "(Optional) Whether to provision the VM agent on the virtual machine."
  type        = bool
  default     = true
}

variable "reboot_setting" {
  description = "(Optional) The reboot setting for the virtual machine."
  type        = string
  default     = "IfRequired"

  validation {
    condition     = contains(["Always", "IfRequired", "Never"], var.reboot_setting)
    error_message = "reboot_setting must be one of 'Always', 'IfRequired', or 'Never'."
  }
}

variable "secret" {
  description = "(Optional) Configuration for secrets used in the virtual machine."
  type = list(object({
    key_vault_id = string
    certificate = optional(list(object({
      url = string
    })), [])
  }))
  default = []
}

variable "secure_boot_enabled" {
  description = "(Optional) Whether secure boot is enabled for the virtual machine."
  type        = bool
  default     = false
}

variable "size" {
  description = "(Optional) The size of the virtual machine. Link to Azure VM sizes: https://docs.microsoft.com/en-us/azure/virtual-machines/sizes"
  type        = string
}

variable "source_image_id" {
  description = "(Optional) The ID of the source image to use for the virtual machine. If provided, `source_image_reference` should be null."
  type        = string
  default     = null
}

variable "source_image_reference" {
  description = <<DESCRIPTION
  (Optional) The source image reference for the virtual machine.
  `publisher` is the publisher of the image.
  `offer` is the offer of the image.
  `sku` is the SKU of the image.
  `version` is the version of the image (default is "latest").
  If `source_image_id` is provided, this variable should be null.
  DESCRIPTION
  type = object({
    publisher = string
    offer     = string
    sku       = string
    version   = string
  })
  default = null
}

variable "tags" {
  description = "(Optional) A map of tags to assign to the virtual machine."
  type        = map(string)
  default     = {}
}

variable "termination_notification" {
  description = <<DESCRIPTION
  (Optional) Configuration for termination notifications.
  `enabled` indicates whether termination notifications are enabled (default is false).
  `timeout` specifies the timeout for the termination notification (default is "PT15M", which is 15 minutes).
  DESCRIPTION
  type = list(object({
    enabled = optional(bool, false)     # Default is false
    timeout = optional(string, "PT15M") # Default timeout is 15 minutes
  }))
  default = []

  validation {
    condition = alltrue([
      length(var.termination_notification) == 0 || alltrue([for notification in var.termination_notification : (
        can(regex("^(PT\\d+H)?(PT\\d+M)?(PT\\d+S)?$", notification.timeout)) && // ISO 8601 duration format
        (notification.enabled == true || notification.enabled == false)
      )])
    ])
    error_message = "termination_notification must be a valid configuration with enabled as boolean and timeout in ISO 8601 format."
  }
}

variable "user_data" {
  description = "(Optional) User data to be passed to the virtual machine."
  type        = string
  default     = null
}

variable "vtpm_enabled" {
  description = "(Optional) Whether vTPM is enabled for the virtual machine."
  type        = bool
  default     = false
}


variable "zone" {
  description = <<DESCRIPTION
  (Optional) The availability zone for the virtual machine.
  If not specified, the virtual machine will not be placed in a specific zone.
  If specified, it must be a valid Azure availability zone (e.g., "1", "2", "3").
  DESCRIPTION
  type        = string
  default     = null

  validation {
    condition     = var.zone == null || can(regex("^[1-3]$", var.zone))
    error_message = "zone must be null or a valid Azure availability zone (1, 2, or 3)."
  }
}