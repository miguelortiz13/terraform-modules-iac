# azure/stack-web-completa

Frontend en Static Web App con el [`stack-web-api`](../stack-web-api) detrás (plan 14 de CloudOps Copilot). La Static Web App es Free en tier S y Standard (con SLA) en M y L; recibe la URL del API como `API_URL`.

## Uso

```hcl
module "stack_tienda" {
  source = "git::https://github.com/miguelortiz13/terraform-modules-iac.git//modules/azure/stack-web-completa?ref=v0.5.0"

  project     = "nexpos"
  environment = "prod"
  location    = "eastus2"
  name        = "tienda"
  tier        = "M"
  owner       = "ana@contoso.com"
  repository  = "acme/nexpos-infra"
  sql         = true
}
```

<!-- BEGIN_TF_DOCS -->
### Requirements

| Name | Version |
| ---- | ------- |
| terraform | >= 1.9.0 |
| azurerm | >= 5.0, < 6.0 |

### Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| stack | ../stack-web-api | n/a |
| web | ../static-web-app | n/a |

### Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| environment | Entorno: dev, qa, prod o lab. | `string` | n/a | yes |
| location | Región de Azure. | `string` | n/a | yes |
| name | Nombre del stack (3 a 10 minúsculas o números). | `string` | n/a | yes |
| owner | Tag Owner. | `string` | n/a | yes |
| project | Proyecto (minúsculas y números). | `string` | n/a | yes |
| repository | Tag Repository (owner/repo). | `string` | n/a | yes |
| apps | Container Apps del API (ver stack-web-api). | ```map(object({ image = optional(string, "mcr.microsoft.com/k8se/quickstart:latest") target_port = optional(number, 80) external = optional(bool, true) }))``` | ```{ "api": {} }``` | no |
| budget\_amount | Presupuesto mensual en USD. null = el del tier. | `number` | `null` | no |
| budget\_contact\_emails | Correos de las alertas del presupuesto. | `list(string)` | `[]` | no |
| container\_app\_environment\_id | Entorno de Container Apps existente (adopción). null = crea el suyo. | `string` | `null` | no |
| expires\_on | Vencimiento de un ambiente efímero (AAAA-MM-DD, tag ExpiresOn). | `string` | `null` | no |
| request\_id | Solicitud de CloudOps Copilot (tag StackRequest). | `string` | `null` | no |
| sql | Base Azure SQL serverless. | `bool` | `false` | no |
| storage | Storage del stack (ver stack-web-api). | ```object({ containers = optional(set(string), []) queues = optional(set(string), []) })``` | `null` | no |
| tier | S, M o L (ver stack-web-api). | `string` | `"S"` | no |
| web\_location | Región de la Static Web App (solo algunas la ofrecen). | `string` | `"eastus2"` | no |

### Outputs

| Name | Description |
| ---- | ----------- |
| identity\_principal\_id | Principal de la identidad del stack. |
| key\_vault\_uri | Bóveda del stack. |
| resource\_group\_name | Grupo de recursos del stack. |
| tags | Tags del stack. |
| urls | URL del API de cada app. |
| web\_url | URL del frontend. |
<!-- END_TF_DOCS -->
