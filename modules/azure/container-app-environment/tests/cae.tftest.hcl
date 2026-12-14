mock_provider "azurerm" {}

variables {
  name                = "cae-demo-dev-eus2"
  resource_group_name = "rg-demo-dev-eus2"
  location            = "eastus2"
  tags                = {}
}

run "sin_logs_por_defecto" {
  command = plan

  assert {
    condition     = azurerm_container_app_environment.this.log_analytics_workspace_id == null
    error_message = "Por defecto el entorno no debe enviar logs a Log Analytics (costo)."
  }
}

run "con_azure_files" {
  command = plan

  variables {
    storages            = { data = { account_name = "stdemo", share_name = "data" } }
    storage_access_keys = { data = "clave" }
  }

  assert {
    condition     = azurerm_container_app_environment_storage.this["data"].access_mode == "ReadWrite"
    error_message = "Debe registrar el recurso compartido en el entorno."
  }
}

run "interno_con_perfil_de_consumo" {
  command = plan

  variables {
    infrastructure_subnet_id       = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg/providers/Microsoft.Network/virtualNetworks/vnet/subnets/cae"
    internal_load_balancer_enabled = true
    workload_profiles              = [{ name = "Consumption", workload_profile_type = "Consumption" }]
  }

  assert {
    condition     = azurerm_container_app_environment.this.internal_load_balancer_enabled == true
    error_message = "Debe quedar interno."
  }

  assert {
    condition     = length(azurerm_container_app_environment.this.workload_profile) == 1
    error_message = "Debe llevar el perfil de consumo."
  }
}

run "interno_sin_subred_falla" {
  command = plan

  variables {
    internal_load_balancer_enabled = true
  }

  expect_failures = [azurerm_container_app_environment.this]
}
