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

run "jobs_storage_y_cola_sin_apps" {
  command = plan

  variables {
    jobs = { diario = { cron = "0 3 * * *" } }
  }

  assert {
    condition     = length(module.stack.urls) == 0
    error_message = "Un worker no tiene apps con endpoint."
  }
}

run "sin_jobs_no" {
  command = plan

  variables {
    jobs = {}
  }

  expect_failures = [var.jobs]
}
