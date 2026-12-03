data "azurerm_client_config" "current" {}

locals {
  project = "orders"
  envs    = ["dev", "prod"]
  tags = {
    project    = "azure-serverless-order-platform"
    managed_by = "terraform"
  }
}

# ---------- Terraform state storage ----------

resource "azurerm_resource_group" "tfstate" {
  name     = "rg-${local.project}-tfstate"
  location = var.location
  tags     = local.tags
}

resource "azurerm_storage_account" "tfstate" {
  name                            = "st${local.project}tfstate${var.name_suffix}"
  resource_group_name             = azurerm_resource_group.tfstate.name
  location                        = azurerm_resource_group.tfstate.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false

  blob_properties {
    versioning_enabled = true

    delete_retention_policy {
      days = 7
    }
  }

  tags = local.tags
}

resource "azurerm_storage_container" "tfstate" {
  name                  = "tfstate"
  storage_account_id    = azurerm_storage_account.tfstate.id
  container_access_type = "private"
}

# ---------- Environment resource groups ----------

resource "azurerm_resource_group" "env" {
  for_each = toset(local.envs)

  name     = "rg-${local.project}-${each.key}"
  location = var.location
  tags     = merge(local.tags, { environment = each.key })
}

# ---------- Pipeline identity and its roles ----------

resource "azurerm_user_assigned_identity" "pipeline" {
  name                = "id-${local.project}-pipeline"
  resource_group_name = azurerm_resource_group.tfstate.name
  location            = azurerm_resource_group.tfstate.location
  tags                = local.tags
}

resource "azurerm_role_assignment" "pipeline_contributor" {
  for_each = azurerm_resource_group.env

  scope                = each.value.id
  role_definition_name = "Contributor"
  principal_id         = azurerm_user_assigned_identity.pipeline.principal_id
  principal_type       = "ServicePrincipal"
}

resource "azurerm_role_assignment" "pipeline_state_data" {
  scope                = azurerm_storage_account.tfstate.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azurerm_user_assigned_identity.pipeline.principal_id
  principal_type       = "ServicePrincipal"
}

resource "azurerm_role_assignment" "pipeline_state_reader" {
  scope                = azurerm_storage_account.tfstate.id
  role_definition_name = "Reader"
  principal_id         = azurerm_user_assigned_identity.pipeline.principal_id
  principal_type       = "ServicePrincipal"
}

# ---------- Your own data access ----------
# Azure splits "manage the resource" from "use the data inside it".
# Owner can create a Key Vault but can't read its secrets, so you get data roles too.

resource "azurerm_role_assignment" "me_state_data" {
  scope                = azurerm_storage_account.tfstate.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = data.azurerm_client_config.current.object_id
}

resource "azurerm_role_assignment" "me_kv_secrets_officer" {
  for_each = azurerm_resource_group.env

  scope                = each.value.id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = data.azurerm_client_config.current.object_id
}

resource "azurerm_role_assignment" "me_servicebus_owner" {
  for_each = azurerm_resource_group.env

  scope                = each.value.id
  role_definition_name = "Azure Service Bus Data Owner"
  principal_id         = data.azurerm_client_config.current.object_id
}