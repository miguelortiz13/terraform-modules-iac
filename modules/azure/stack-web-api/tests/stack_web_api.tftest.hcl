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
  name        = "pagos"
  owner       = "ana@contoso.example"
  repository  = "acme/pagos"
  request_id  = "12"
}

run "tier_s_escala_a_cero_con_lo_minimo" {
  command = plan

  assert {
    condition     = module.apps["api"].name == "ca-demo-dev-eus2-pagos-api"
    error_message = "La app se nombra con el estándar del módulo naming."
  }
  assert {
    condition     = length(module.sql) == 0 && length(module.storage) == 0 && length(module.jobs) == 0
    error_message = "Sin opcionales, el stack no crea base, storage ni jobs."
  }
  assert {
    condition     = local.t.min == 0 && local.t.budget == 10
    error_message = "Tier S: escala a cero y presupuesto de 10 USD."
  }
  assert {
    condition     = module.naming.tags["Stack"] == "web-api" && module.naming.tags["StackRequest"] == "12" && module.naming.tags["Tier"] == "S" && module.naming.tags["Service"] == "pagos"
    error_message = "Las tags Stack, StackRequest y Tier permiten que la plataforma verifique el stack."
  }
}

run "tier_m_con_base_storage_cola_y_job" {
  command = plan

  variables {
    tier    = "M"
    sql     = true
    storage = { containers = ["fotos"], queues = ["pedidos"] }
    jobs    = { cierre = { cron = "0 3 * * *" } }
  }

  assert {
    condition     = length(module.sql) == 1 && length(module.storage) == 1 && length(module.jobs) == 1
    error_message = "Los opcionales pedidos se crean."
  }
  assert {
    condition     = local.t.min == 1 && local.t.vcores == 2 && local.t.replication == "ZRS"
    error_message = "Tier M: una réplica mínima, 2 vCores y ZRS."
  }
}

run "adopta_un_entorno_existente_y_vence" {
  command = plan

  variables {
    container_app_environment_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg/providers/Microsoft.App/managedEnvironments/cae"
    expires_on                   = "2027-01-31"
  }

  assert {
    condition     = length(module.environment) == 0
    error_message = "Con un entorno existente no se crea otro."
  }
  assert {
    condition     = module.naming.tags["ExpiresOn"] == "2027-01-31"
    error_message = "Un ambiente efímero lleva su vencimiento en las tags."
  }
}

run "tier_invalido" {
  command = plan

  variables {
    tier = "XL"
  }

  expect_failures = [var.tier]
}
