# Stack web-api (plan 14 de CloudOps Copilot): todo lo que un servicio necesita, conectado y con su presupuesto.
# La conexión entre recursos (identidad, secretos, logs, presupuesto) la resuelve el módulo, no quien lo usa.

locals {
  # Lo que cambia por tier. Costos de referencia en el README.
  tiers = {
    S = { cpu = 0.25, memory = "0.5Gi", min = 0, max = 1, vcores = 1, sql_exceso = "AutoPause", logs = 30, quota_gb = 0.15, replication = "LRS", budget = 10 }
    M = { cpu = 0.5, memory = "1Gi", min = 1, max = 3, vcores = 2, sql_exceso = "BillOverUsage", logs = 60, quota_gb = 1, replication = "ZRS", budget = 100 }
    L = { cpu = 1, memory = "2Gi", min = 2, max = 5, vcores = 4, sql_exceso = "BillOverUsage", logs = 90, quota_gb = 5, replication = "GZRS", budget = 400 }
  }
  t = local.tiers[var.tier]

  extra_tags = merge(
    { Stack = var.stack_type, Tier = var.tier, Service = var.name },
    var.request_id == null ? {} : { StackRequest = var.request_id },
    var.expires_on == null ? {} : { ExpiresOn = var.expires_on },
  )
  names   = module.naming.names
  tags    = module.naming.tags
  cae_id  = var.container_app_environment_id != null ? var.container_app_environment_id : module.environment[0].id
  storage = var.storage != null
}

data "azurerm_client_config" "current" {}

module "naming" {
  source = "../naming"

  project     = var.project
  environment = var.environment
  location    = var.location
  instance    = var.name
  unique_seed = "${data.azurerm_client_config.current.subscription_id}-${var.name}"
  owner       = var.owner
  repository  = var.repository
  extra_tags  = local.extra_tags
}

module "rg" {
  source = "../resource-group"

  name     = local.names.resource_group
  location = var.location
  tags     = local.tags
}

module "logs" {
  source = "../log-analytics"

  name                = local.names.log_analytics_workspace
  resource_group_name = module.rg.name
  location            = var.location
  tags                = local.tags
  retention_in_days   = local.t.logs
  daily_quota_gb      = local.t.quota_gb
}

module "environment" {
  source = "../container-app-environment"
  count  = var.container_app_environment_id == null ? 1 : 0

  name                       = local.names.container_app_environment
  resource_group_name        = module.rg.name
  location                   = var.location
  tags                       = local.tags
  log_analytics_workspace_id = module.logs.id
}

module "identity" {
  source = "../user-assigned-identity"

  name                = local.names.user_assigned_identity
  resource_group_name = module.rg.name
  location            = var.location
  tags                = local.tags
  role_assignments = local.storage ? {
    blobs = { scope = module.storage[0].id, role_definition_name = "Storage Blob Data Contributor" }
    colas = { scope = module.storage[0].id, role_definition_name = "Storage Queue Data Contributor" }
  } : {}
}

module "key_vault" {
  source = "../key-vault"

  name                       = local.names.key_vault
  resource_group_name        = module.rg.name
  location                   = var.location
  tags                       = local.tags
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  soft_delete_retention_days = var.environment == "prod" ? 90 : 7
  role_assignments = {
    stack = { principal_id = module.identity.principal_id, role_definition_name = "Key Vault Secrets User" }
  }
}

module "apps" {
  source   = "../container-app"
  for_each = var.apps

  name                         = "${local.names.container_app}-${each.key}"
  resource_group_name          = module.rg.name
  container_app_environment_id = local.cae_id
  tags                         = local.tags
  image                        = each.value.image
  cpu                          = local.t.cpu
  memory                       = local.t.memory
  min_replicas                 = local.t.min
  max_replicas                 = local.t.max
  identity_ids                 = [module.identity.id]
  ingress                      = { target_port = each.value.target_port, external = each.value.external }
  env = merge(
    { AZURE_CLIENT_ID = module.identity.client_id, KEY_VAULT_URI = module.key_vault.vault_uri },
    var.sql ? { DB_SERVER = module.sql[0].server_fqdn, DB_NAME = module.sql[0].database_name } : {},
    local.storage ? { BLOB_ENDPOINT = module.storage[0].primary_blob_endpoint, QUEUE_ENDPOINT = module.storage[0].queue_endpoint } : {},
  )
}

module "jobs" {
  source   = "../container-app-job"
  for_each = var.jobs

  name                         = "${local.names.container_app_job}-${each.key}"
  resource_group_name          = module.rg.name
  location                     = var.location
  container_app_environment_id = local.cae_id
  tags                         = local.tags
  cron_expression              = each.value.cron
  image                        = each.value.image
  command                      = each.value.command
  cpu                          = local.t.cpu
  memory                       = local.t.memory
  identity_ids                 = [module.identity.id]
  env = merge(
    { AZURE_CLIENT_ID = module.identity.client_id, KEY_VAULT_URI = module.key_vault.vault_uri },
    var.sql ? { DB_SERVER = module.sql[0].server_fqdn, DB_NAME = module.sql[0].database_name } : {},
    local.storage ? { BLOB_ENDPOINT = module.storage[0].primary_blob_endpoint, QUEUE_ENDPOINT = module.storage[0].queue_endpoint } : {},
  )
}

module "sql" {
  source = "../mssql-serverless-free"
  count  = var.sql ? 1 : 0

  server_name                    = local.names.mssql_server
  database_name                  = local.names.mssql_database
  resource_group_name            = module.rg.name
  location                       = var.location
  tags                           = local.tags
  max_vcores                     = local.t.vcores
  free_limit_exhaustion_behavior = local.t.sql_exceso
  entra_admin = {
    login_username = local.names.user_assigned_identity
    object_id      = module.identity.principal_id
  }
}

module "storage" {
  source = "../storage-account"
  count  = local.storage ? 1 : 0

  name                  = local.names.storage_account
  resource_group_name   = module.rg.name
  location              = var.location
  tags                  = local.tags
  replication_type      = local.t.replication
  versioning_enabled    = var.tier != "S"
  blob_soft_delete_days = var.tier == "L" ? 30 : var.tier == "M" ? 14 : 7
  containers            = try(var.storage.containers, [])
  queues                = try(var.storage.queues, [])
}

module "budget" {
  source = "../budget"

  name           = local.names.budget
  scope_type     = "resource_group"
  scope_id       = module.rg.id
  amount         = coalesce(var.budget_amount, local.t.budget)
  contact_emails = length(var.budget_contact_emails) > 0 ? var.budget_contact_emails : [var.owner]
}
