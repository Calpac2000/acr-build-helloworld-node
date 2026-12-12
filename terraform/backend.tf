terraform {
  backend "azurerm" {
    resource_group_name  = "rg-terraform-state"
    storage_account_name = "tfstatecalvinlab"
    container_name       = "tfstate"
    key                  = "acr-quick-task.tfstate"

    use_azuread_auth = true
    use_cli          = true
  }
}