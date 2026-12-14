variable "name" {
  description = "Nombre (usa `module.naming.names.container_app_environment`)."
  type        = string
}

variable "resource_group_name" {
  description = "Grupo de recursos."
  type        = string
}

variable "location" {
  description = "Región de Azure."
  type        = string
}

variable "tags" {
  description = "Etiquetas."
  type        = map(string)
}

variable "log_analytics_workspace_id" {
  description = "Workspace para los logs de las apps. `null` = sin Log Analytics (USD 0; los logs se ven en vivo con `az containerapp logs show`)."
  type        = string
  default     = null
}

variable "infrastructure_subnet_id" {
  description = "Subred para integrar el entorno en una VNet (mínimo /23 en entornos solo de consumo). `null` = red administrada por Azure, sin costo."
  type        = string
  default     = null
}

variable "internal_load_balancer_enabled" {
  description = "Entorno interno: sin IP pública, solo alcanzable desde la VNet o por Private Link (p. ej. Front Door Premium). Exige `infrastructure_subnet_id`."
  type        = bool
  default     = false
}

variable "workload_profiles" {
  description = <<-EOT
    Workload profiles del entorno. Vacío = entorno solo de consumo (sin costo fijo). Private Link desde Front Door exige
    workload profiles: `[{ name = "Consumption", workload_profile_type = "Consumption" }]` sigue sin cargo fijo.
    Cambiarlo en un entorno existente lo recrea.
  EOT
  type = list(object({
    name                  = string
    workload_profile_type = string
    minimum_count         = optional(number)
    maximum_count         = optional(number)
  }))
  default = []
}

variable "storages" {
  description = "Recursos compartidos de Azure Files montables por las apps. La clave es el nombre del storage dentro del entorno."
  type = map(object({
    account_name = string
    share_name   = string
    access_mode  = optional(string, "ReadWrite")
  }))
  default = {}
}

variable "storage_access_keys" {
  description = "Claves de las cuentas de `storages`, con la misma clave del mapa."
  type        = map(string)
  default     = {}
  sensitive   = true
}
