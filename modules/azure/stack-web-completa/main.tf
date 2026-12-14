# Stack web-completa (plan 14): el frontend en Static Web App y el web-api detrás. Free en S; Standard (SLA) en M y L.
module "stack" {
  source = "../stack-web-api"

  project                      = var.project
  environment                  = var.environment
  location                     = var.location
  name                         = var.name
  tier                         = var.tier
  sql                          = var.sql
  container_app_environment_id = var.container_app_environment_id
  budget_amount                = var.budget_amount
  budget_contact_emails        = var.budget_contact_emails
  owner                        = var.owner
  repository                   = var.repository
  request_id                   = var.request_id
  expires_on                   = var.expires_on
  stack_type                   = "web-completa"
  apps                         = var.apps
  storage                      = var.storage
}

module "web" {
  source = "../static-web-app"

  name                = "stapp-${var.project}-${var.environment}-${var.name}"
  resource_group_name = module.stack.resource_group_name
  location            = var.web_location
  tags                = module.stack.tags
  sku                 = var.tier == "S" ? "Free" : "Standard"
  app_settings        = { API_URL = try(values(module.stack.urls)[0], "") }
}
