# azure-terraform-modules

This repository contains Azure Terraform modules in a single place so they can be organized under one top-level folder.

## Repository structure

Each module is stored as its own folder, for example:

- [azurerm-linux-virtual-machine-tf-module](azurerm-linux-virtual-machine-tf-module)
- [azurerm-resource-group-tf-module](azurerm-resource-group-tf-module)
- [azurerm-storage-account-tf-module](azurerm-storage-account-tf-module)

A reusable scaffold is available in [repo-structure-template](repo-structure-template).

## Creating a new module folder

To create a new module folder from the template, run:

```bash
cd /home/j/Desktop/github/azure-terraform-modules
cp -R repo-structure-template/. azurerm-<module-name>-tf-module/
```

Replace `<module-name>` with the name of your module. This creates a new folder with the standard Terraform module structure.

## Notes on repository organization

A decision was made to keep all Azure modules in this single repository instead of creating a separate GitHub repository for each module. This makes it easier to access and manage related modules from one shared folder.

## Related workflow

This repository can also be used alongside the Terraform GitHub repo provisioning setup in the sibling project for creating GitHub repositories. That setup provisions the repo itself, but it does not create commits or push module code.

## Changelog

See [CHANGELOG.md](CHANGELOG.md) for recent updates.
