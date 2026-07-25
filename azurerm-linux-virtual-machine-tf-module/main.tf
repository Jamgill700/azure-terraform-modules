resource "random_id" "name" {
  byte_length = 4
}

resource "azurerm_network_interface" "main" {
  name                = "${local.vm_name}-nic"
  location            = var.location
  resource_group_name = var.resource_group_name

  dynamic "ip_configuration" {
    for_each = var.ip_configuration
    content {
      name                          = ip_configuration.value.name
      subnet_id                     = ip_configuration.value.subnet_id
      private_ip_address_allocation = ip_configuration.value.private_ip_address_allocation
      private_ip_address            = ip_configuration.value.private_ip_address
      public_ip_address_id          = ip_configuration.value.public_ip_address_id
      primary                       = ip_configuration.value.primary
    }
  }
}

resource "azurerm_linux_virtual_machine" "main" {
  name                            = local.vm_name
  resource_group_name             = var.resource_group_name
  location                        = var.location
  license_type                    = var.license_type
  size                            = var.size
  admin_username                  = var.admin_username # "adminuser"
  admin_password                  = var.disable_password_authentication == false ? var.admin_password : null
  allow_extension_operations      = var.allow_extension_operations
  availability_set_id             = var.availability_set_id
  computer_name                   = var.computer_name != null ? var.computer_name : local.vm_name
  custom_data                     = var.custom_data
  disable_password_authentication = var.disable_password_authentication
  disk_controller_type            = var.disk_controller_type
  encryption_at_host_enabled      = var.encryption_at_host_enabled
  extensions_time_budget          = var.extensions_time_budget
  patch_assessment_mode           = var.patch_assessment_mode
  patch_mode                      = var.patch_mode
  platform_fault_domain           = var.platform_fault_domain
  provision_vm_agent              = var.provision_vm_agent
  reboot_setting                  = var.reboot_setting
  secure_boot_enabled             = var.secure_boot_enabled
  source_image_id                 = var.source_image_id
  user_data                       = var.user_data
  vtpm_enabled                    = var.vtpm_enabled
  # virtual_machine_scale_set_id = var.virtual_machine_scale_set_id # in preview, not available in stable version
  zone = var.zone

  network_interface_ids = concat(
    [azurerm_network_interface.main.id],
    var.network_interface_ids
  )

  dynamic "additional_capabilities" {
    for_each = var.additional_capabilities
    content {
      # The additional_capabilities block is used to specify additional capabilities for the virtual machine.
      # It can include features like ultra SSD support and hibernation.
      ultra_ssd_enabled   = additional_capabilities.value.ultra_ssd_enabled
      hibernation_enabled = additional_capabilities.value.hibernation_enabled
    }
  }

  dynamic "admin_ssh_key" {
    for_each = var.admin_ssh_keys
    content {
      # The admin_ssh_key block is used to specify SSH keys for the admin user.
      # It can be used instead of admin_password for passwordless authentication.
      # The public key should be provided in the file format.
      # Example: "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQC..."
      username   = admin_ssh_key.value.username
      public_key = admin_ssh_key.value.public_key
    }
  }

  dynamic "boot_diagnostics" {
    for_each = var.boot_diagnostics
    content {
      storage_account_uri = boot_diagnostics.value.storage_account_uri
    }
  }

  dynamic "gallery_application" {
    for_each = var.gallery_application
    content {
      version_id                                  = gallery_application.value.version
      automatic_upgrade_enabled                   = gallery_application.value.automatic_upgrade_enabled
      configuration_blob_uri                      = gallery_application.value.configuration_blob_uri
      order                                       = gallery_application.value.order
      tag                                         = gallery_application.value.tag
      treat_failure_as_deployment_failure_enabled = gallery_application.value.treat_failure_as_deployment_failure_enabled
    }
  }

  dynamic "identity" {
    for_each = var.identity
    content {
      type         = identity.value.type
      identity_ids = identity.value.identity_ids
    }
  }

  lifecycle {
    ignore_changes = [
      network_interface_ids,
      admin_ssh_key,
      identity,
      os_disk,
      secret,
      source_image_reference,
    ]

    precondition {
      condition     = var.source_image_id == null && var.source_image_reference == null
      error_message = "Either source_image_id or source_image_reference must be provided."
    }
  }

  os_disk {
    caching                          = var.os_disk.caching
    storage_account_type             = var.os_disk.storage_account_type
    disk_size_gb                     = var.os_disk.disk_size_gb
    write_accelerator_enabled        = var.os_disk.write_accelerator_enabled
    disk_encryption_set_id           = var.os_disk.disk_encryption_set_id
    name                             = var.os_disk.name
    secure_vm_disk_encryption_set_id = var.os_disk.secure_vm_disk_encryption_set_id
    security_encryption_type         = var.os_disk.security_encryption_type
    dynamic "diff_disk_settings" {
      for_each = var.os_disk.diff_disk_settings
      content {
        option    = diff_disk_settings.value.option
        placement = diff_disk_settings.value.placement
      }
    }
  }

  dynamic "secret" {
    for_each = var.secret
    content {
      dynamic "certificate" {
        for_each = secret.value.certificate
        content {
          url = certificate.value.url
        }
      }
      key_vault_id = secret.value.key_vault_id
    }
  }

  dynamic "source_image_reference" {
    for_each = var.source_image_reference
    content {
      publisher = source_image_reference.value.publisher
      offer     = source_image_reference.value.offer
      sku       = source_image_reference.value.sku
      version   = source_image_reference.value.version
    }
  }

  tags = var.tags

  dynamic "termination_notification" {
    for_each = var.termination_notification
    content {
      enabled = termination_notification.value.enabled
      timeout = termination_notification.value.timeout
    }
  }
}
