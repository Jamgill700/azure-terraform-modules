

<!-- BEGIN_TF_DOCS -->
# Azure User Assigned Managed Identity Terraform Module

## Overview

This module creates an Azure User Assigned Managed Identity in a specified resource group and location.

## Features

- Creates an Azure User Assigned Managed Identity
- Supports custom naming and resource group placement
- Supports optional isolation scope configuration
- Exposes identity IDs and principal details as outputs

## Diagram

```text
Azure Resource Group
└── User Assigned Managed Identity
```

## Links

- [Azure User Assigned Managed Identity Documentation](https://learn.microsoft.com/azure/active-directory/managed-identities-azure-resources/overview)
- [Terraform azurerm\_user\_assigned\_identity resource](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/user_assigned_identity)

## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | ~> 1.0 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | ~> 4.0 |
| <a name="requirement_random"></a> [random](#requirement\_random) | 3.6.3 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | ~> 4.0 |

# Examples

```hcl
# example variables.tf


# example main.tf

```

## Resources

| Name | Type |
| ---- | ---- |
| [azurerm_user_assigned_identity.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/user_assigned_identity) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_location"></a> [location](#input\_location) | The location/region where the virtual machine will be created. | `string` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | The name of the User Assigned Managed Identity. | `string` | n/a | yes |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | The name of the resource group in which the resources will be created. | `string` | n/a | yes |
| <a name="input_isolation_scope"></a> [isolation\_scope](#input\_isolation\_scope) | The isolation scope of the User Assigned Managed Identity. The only possible value is Regional | `string` | `"Regional"` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_client_id"></a> [client\_id](#output\_client\_id) | The User Assigned Identity Client ID. |
| <a name="output_id"></a> [id](#output\_id) | The User Assigned Identity ID. |
| <a name="output_principal_id"></a> [principal\_id](#output\_principal\_id) | The User Assigned Identity Principal ID. |
<!-- END_TF_DOCS -->