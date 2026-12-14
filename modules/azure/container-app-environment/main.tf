# Entorno de Container Apps solo de consumo (sin workload profiles).
#
# Un entorno con workload profiles cobra una tarifa de gestión por hora
# aunque no haya apps corriendo; el de consumo no tiene costo fijo y las apps
# reciben el cupo gratis mensual de la suscripción (180.000 vCPU-s,
# 360.000 GiB-s y 2 millones de solicitudes).

resource "azurerm_container_app_environment" "this" {
  name                       = var.name
  resource_group_name        = var.resource_group_name
  location                   = var.location
  log_analytics_workspace_id = var.log_analytics_workspace_id
  logs_destination           = var.log_analytics_workspace_id == null ? null : "log-analytics"
  infrastructure_subnet_id   = var.infrastructure_subnet_id
  tags                       = var.tags

  internal_load_balancer_enabled = var.internal_load_balancer_enabled ? true : null

  lifecycle {
    precondition {
      condition     = !var.internal_load_balancer_enabled || var.infrastructure_subnet_id != null
      error_message = "Un entorno interno necesita infrastructure_subnet_id."
    }
  }

  # Solo el perfil Consumption no tiene cargo fijo; los dedicados cobran por hora aunque no haya apps.
  dynamic "workload_profile" {
    for_each = var.workload_profiles
    content {
      name                  = workload_profile.value.name
      workload_profile_type = workload_profile.value.workload_profile_type
      minimum_count         = workload_profile.value.minimum_count
      maximum_count         = workload_profile.value.maximum_count
    }
  }
}

resource "azurerm_container_app_environment_storage" "this" {
  for_each = var.storages

  name                         = each.key
  container_app_environment_id = azurerm_container_app_environment.this.id
  account_name                 = each.value.account_name
  share_name                   = each.value.share_name
  access_key                   = var.storage_access_keys[each.key]
  access_mode                  = each.value.access_mode
}
