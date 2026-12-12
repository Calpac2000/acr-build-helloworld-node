resource "azurerm_container_group" "hello_world_mi" {
  name                = "aci-helloworld-mi"
  location            = data.azurerm_resource_group.lab.location
  resource_group_name = data.azurerm_resource_group.lab.name

  ip_address_type = "Public"
  dns_name_label  = "aci-calvin-helloworld-mi"
  os_type         = "Linux"

  identity {
    type = "UserAssigned"

    identity_ids = [
      azurerm_user_assigned_identity.acr_identity.id
    ]
  }

  image_registry_credential {
    server = azurerm_container_registry.acr.login_server

    user_assigned_identity_id = azurerm_user_assigned_identity.acr_identity.id
  }

  container {
    name   = "helloworld"
    image  = "${azurerm_container_registry.acr.login_server}/helloworld:v1"
    cpu    = 1
    memory = 1.5

    ports {
      port     = 80
      protocol = "TCP"
    }
  }

  depends_on = [
    azurerm_role_assignment.managed_identity_acr_pull
  ]

  tags = {
    environment = "lab"
    project     = "acr-quick-task"
  }
}