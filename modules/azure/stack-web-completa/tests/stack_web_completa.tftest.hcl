mock_provider "azurerm" {
  mock_data "azurerm_client_config" {
    defaults = {
      subscription_id = "00000000-0000-0000-0000-000000000000"
      tenant_id       = "00000000-0000-0000-0000-000000000001"
    }
  }
}

variables {
  project     = "demo"
  environment = "dev"
  location    = "eastus2"
  name        = "cierre"
  owner       = "ana@contoso.example"
  repository  = "acme/cierre"
}

run "frontend_y_api_con_la_tag_del_stack" {
  command = plan

  assert {
    condition     = length(module.stack.urls) == 1 && module.stack.tags["Stack"] == "web-completa"
    error_message = "Trae el API y se etiqueta como web-completa."
  }
}
