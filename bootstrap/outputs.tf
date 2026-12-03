output "tenant_id" {
  value = data.azurerm_client_config.current.tenant_id
}

output "subscription_id" {
  value = data.azurerm_client_config.current.subscription_id
}

output "state_resource_group" {
  value = azurerm_resource_group.tfstate.name
}

output "state_storage_account" {
  value = azurerm_storage_account.tfstate.name
}

output "pipeline_identity_client_id" {
  value = azurerm_user_assigned_identity.pipeline.client_id
}

output "pipeline_identity_principal_id" {
  value = azurerm_user_assigned_identity.pipeline.principal_id
}

output "env_resource_groups" {
  value = { for k, rg in azurerm_resource_group.env : k => rg.name }
}