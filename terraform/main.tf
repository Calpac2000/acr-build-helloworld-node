data "azurerm_resource_group" "lab" {
  name = "rg-calvin-lab"
}

resource "azurerm_container_registry" "acr" {
  name                = "acrcalvinquicktask"
  resource_group_name = data.azurerm_resource_group.lab.name
  location            = data.azurerm_resource_group.lab.location
  sku                 = "Premium"
  admin_enabled       = false

  tags = {
    environment = "lab"
    project     = "acr-quick-task"
  }
}

data "azurerm_client_config" "current" {}

resource "azurerm_key_vault" "lab" {
  name                = "acrcalvinquicktask-vault"
  location            = data.azurerm_resource_group.lab.location
  resource_group_name = data.azurerm_resource_group.lab.name

  tenant_id = data.azurerm_client_config.current.tenant_id

  sku_name = "standard"

  rbac_authorization_enabled = true

  tags = {
    environment = "lab"
    project     = "acr-quick-task"
  }
}

resource "azurerm_role_assignment" "keyvault_secrets_officer" {
  scope                = azurerm_key_vault.lab.id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = data.azurerm_client_config.current.object_id
}

data "azuread_service_principal" "acr_pull" {
  display_name = "acrcalvinquicktask-pull"
}

resource "azurerm_role_assignment" "acr_pull" {
  scope                = azurerm_container_registry.acr.id
  role_definition_name = "AcrPull"
  principal_id         = data.azuread_service_principal.acr_pull.object_id
}

resource "azurerm_user_assigned_identity" "acr_identity" {
  name                = "id-acr-quicktask"
  resource_group_name = data.azurerm_resource_group.lab.name
  location            = data.azurerm_resource_group.lab.location

  tags = {
    environment = "lab"
    project     = "acr-quick-task"
  }
}

resource "azurerm_role_assignment" "managed_identity_acr_pull" {
  scope                = azurerm_container_registry.acr.id
  role_definition_name = "AcrPull"
  principal_id         = azurerm_user_assigned_identity.acr_identity.principal_id
  principal_type       = "ServicePrincipal"
}