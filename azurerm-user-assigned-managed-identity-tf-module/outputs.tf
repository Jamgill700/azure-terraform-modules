
output "id" {
  description = "The User Assigned Identity ID."
  value       = azurerm_user_assigned_identity.this.id
}

output "client_id" {
  description = "The User Assigned Identity Client ID."
  value       = azurerm_user_assigned_identity.this.client_id
}

output "principal_id" {
  description = "The User Assigned Identity Principal ID."
  value       = azurerm_user_assigned_identity.this.principal_id
}
