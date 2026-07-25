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
- [Terraform azurerm_user_assigned_identity resource](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/user_assigned_identity)
