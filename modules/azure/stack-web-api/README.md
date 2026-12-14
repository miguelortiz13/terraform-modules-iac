# azure/stack-web-api

Stack completo para un servicio web (plan 14 de CloudOps Copilot): grupo de recursos, Log Analytics, entorno de Container Apps (o uno existente), identidad administrada, Key Vault, de 1 a n Container Apps y, opcionales, base Azure SQL serverless, storage con contenedores y colas y jobs programados. Cada stack crea su **presupuesto** con alertas y lleva las tags `Stack`, `Tier`, `Service`, `StackRequest` y, si es efímero, `ExpiresOn`. La identidad del stack ya tiene acceso a la bóveda, la base y el storage: las apps no usan claves.

## Tiers

| Tier | Apps y jobs | Réplicas | Base SQL | Storage | Logs | Presupuesto |
|---|---|---|---|---|---|---|
| S | 0,25 vCPU · 0,5 GiB | 0 a 1 (escala a cero) | 1 vCore, se pausa al agotar el cupo gratis | LRS, papelera 7 días | 30 días, 0,15 GB/día | USD 10 |
| M | 0,5 vCPU · 1 GiB | 1 a 3 | hasta 2 vCores, cobra el exceso | ZRS, versionado, 14 días | 60 días, 1 GB/día | USD 100 |
| L | 1 vCPU · 2 GiB | 2 a 5 | hasta 4 vCores | GZRS, versionado, 30 días | 90 días, 5 GB/día | USD 400 |

Costo de referencia: S ≈ USD 0 sin tráfico; M ≈ USD 40 por app más la base; L ≈ USD 155 por app más la base.

## Uso

```hcl
module "stack_pagos" {
  source = "git::https://github.com/miguelortiz13/terraform-modules-iac.git//modules/azure/stack-web-api?ref=v0.5.0"

  project     = "nexpos"
  environment = "dev"
  location    = "eastus2"
  name        = "pagos"
  tier        = "S"
  owner       = "ana@contoso.com"
  repository  = "acme/nexpos-infra"
  request_id  = "42"

  apps    = { api = { target_port = 8080 } }
  sql     = true
  storage = { containers = ["recibos"], queues = ["pagos"] }
}
```

Las apps reciben `AZURE_CLIENT_ID`, `KEY_VAULT_URI` y, según lo que tenga el stack, `DB_SERVER`, `DB_NAME`, `BLOB_ENDPOINT` y `QUEUE_ENDPOINT`.

<!-- BEGIN_TF_DOCS -->
### Requirements

| Name | Version |
| ---- | ------- |
| terraform | >= 1.9.0 |
| azurerm | >= 5.0, < 6.0 |

### Providers

| Name | Version |
| ---- | ------- |
| azurerm | >= 5.0, < 6.0 |

### Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| apps | ../container-app | n/a |
| budget | ../budget | n/a |
| environment | ../container-app-environment | n/a |
| identity | ../user-assigned-identity | n/a |
| jobs | ../container-app-job | n/a |
| key\_vault | ../key-vault | n/a |
| logs | ../log-analytics | n/a |
| naming | ../naming | n/a |
| rg | ../resource-group | n/a |
| sql | ../mssql-serverless-free | n/a |
| storage | ../storage-account | n/a |

### Resources

| Name | Type |
| ---- | ---- |
| [azurerm_client_config.current](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/client_config) | data source |

### Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| environment | Entorno: dev, qa, prod o lab. | `string` | n/a | yes |
| location | Región de Azure. | `string` | n/a | yes |
| name | Nombre del stack (3 a 10 minúsculas o números): instancia en los nombres de sus recursos. | `string` | n/a | yes |
| owner | Tag Owner: correo de quien pidió el stack o del responsable del proyecto. | `string` | n/a | yes |
| project | Proyecto (minúsculas y números): va en los nombres y en la tag Project. | `string` | n/a | yes |
| repository | Tag Repository: repositorio que contiene este código (owner/repo). | `string` | n/a | yes |
| apps | Container Apps del stack: nombre corto => imagen inicial y puerto. Sin apps, el stack es solo de jobs (worker). | ```map(object({ image = optional(string, "mcr.microsoft.com/k8se/quickstart:latest") target_port = optional(number, 80) external = optional(bool, true) }))``` | ```{ "api": {} }``` | no |
| budget\_amount | Presupuesto mensual en USD. null = el del tier (S 10, M 100, L 400). | `number` | `null` | no |
| budget\_contact\_emails | Correos que reciben las alertas del presupuesto. | `list(string)` | `[]` | no |
| container\_app\_environment\_id | Entorno de Container Apps existente (adopción). null = el stack crea el suyo con su Log Analytics. | `string` | `null` | no |
| expires\_on | Fecha (AAAA-MM-DD) en que vence un ambiente efímero (tag ExpiresOn); la plataforma propone su baja ese día. | `string` | `null` | no |
| jobs | Container App Jobs programados: nombre corto => cron, imagen y comando. | ```map(object({ cron = string image = optional(string, "mcr.microsoft.com/k8se/quickstart-jobs:latest") command = optional(list(string), []) }))``` | `{}` | no |
| request\_id | Número de la solicitud de CloudOps Copilot (tag StackRequest): con él la plataforma verifica que el stack existe. | `string` | `null` | no |
| sql | Base Azure SQL serverless (la identidad del stack es su administrador de Entra). | `bool` | `false` | no |
| stack\_type | Valor de la tag Stack (lo fijan los módulos que envuelven a este: stack-worker, stack-web-completa). | `string` | `"web-api"` | no |
| storage | Cuenta de storage del stack con sus contenedores y colas (la identidad lee y escribe). | ```object({ containers = optional(set(string), []) queues = optional(set(string), []) })``` | `null` | no |
| tier | S (escala a cero, gratis o casi), M (siempre encendido) o L (alta disponibilidad). Decide CPU, réplicas, base, retención y presupuesto. | `string` | `"S"` | no |

### Outputs

| Name | Description |
| ---- | ----------- |
| blob\_endpoint | Extremo de blobs, si el stack tiene storage. |
| container\_app\_environment\_id | Entorno de Container Apps (propio o el adoptado). |
| identity\_id | Identidad del stack (para asignarla a otra app). |
| identity\_principal\_id | Principal de la identidad: los complementos le dan acceso con este valor. |
| key\_vault\_uri | Bóveda del stack. |
| log\_analytics\_workspace\_id | Workspace de logs del stack. |
| resource\_group\_name | Grupo de recursos del stack: los complementos se crean aquí. |
| sql\_server | Servidor de la base, si el stack la tiene. |
| tags | Tags del stack (para los complementos). |
| urls | URL de cada app. |
<!-- END_TF_DOCS -->
