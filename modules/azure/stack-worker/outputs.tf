output "resource_group_name" {
  description = "Grupo de recursos del stack."
  value       = module.stack.resource_group_name
}

output "identity_principal_id" {
  description = "Principal de la identidad del stack."
  value       = module.stack.identity_principal_id
}

output "key_vault_uri" {
  description = "Bóveda del stack."
  value       = module.stack.key_vault_uri
}

output "tags" {
  description = "Tags del stack."
  value       = module.stack.tags
}

output "blob_endpoint" {
  description = "Extremo de blobs del worker."
  value       = module.stack.blob_endpoint
}
