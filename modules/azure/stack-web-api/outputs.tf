output "resource_group_name" {
  description = "Grupo de recursos del stack: los complementos se crean aquí."
  value       = module.rg.name
}

output "container_app_environment_id" {
  description = "Entorno de Container Apps (propio o el adoptado)."
  value       = local.cae_id
}

output "identity_id" {
  description = "Identidad del stack (para asignarla a otra app)."
  value       = module.identity.id
}

output "identity_principal_id" {
  description = "Principal de la identidad: los complementos le dan acceso con este valor."
  value       = module.identity.principal_id
}

output "key_vault_uri" {
  description = "Bóveda del stack."
  value       = module.key_vault.vault_uri
}

output "urls" {
  description = "URL de cada app."
  value       = { for k, a in module.apps : k => a.url }
}

output "sql_server" {
  description = "Servidor de la base, si el stack la tiene."
  value       = var.sql ? module.sql[0].server_fqdn : null
}

output "blob_endpoint" {
  description = "Extremo de blobs, si el stack tiene storage."
  value       = local.storage ? module.storage[0].primary_blob_endpoint : null
}

output "log_analytics_workspace_id" {
  description = "Workspace de logs del stack."
  value       = module.logs.id
}

output "tags" {
  description = "Tags del stack (para los complementos)."
  value       = local.tags
}
