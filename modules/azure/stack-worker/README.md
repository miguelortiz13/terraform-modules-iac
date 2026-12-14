# azure/stack-worker

Stack de procesos en segundo plano (plan 14 de CloudOps Copilot): jobs programados con su storage y una cola (`trabajos` por defecto), identidad, Key Vault, logs y presupuesto. Es un [`stack-web-api`](../stack-web-api) sin apps con endpoint; los tiers son los mismos.

## Uso

```hcl
module "stack_cierre" {
  source = "git::https://github.com/miguelortiz13/terraform-modules-iac.git//modules/azure/stack-worker?ref=v0.5.0"

  project     = "nexpos"
  environment = "dev"
  location    = "eastus2"
  name        = "cierre"
  owner       = "ana@contoso.com"
  repository  = "acme/nexpos-infra"

  jobs = { diario = { cron = "0 3 * * *", image = "ghcr.io/acme/cierre:1.0.0" } }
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

### Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| environment | Entorno: dev, qa, prod o lab. | `string` | n/a | yes |
| jobs | Jobs programados (al menos uno): nombre corto => cron, imagen y comando. | ```map(object({ cron = string image = optional(string, "mcr.microsoft.com/k8se/quickstart-jobs:latest") command = optional(list(string), []) }))``` | n/a | yes |
| location | Región de Azure. | `string` | n/a | yes |
| name | Nombre del stack (3 a 10 minúsculas o números). | `string` | n/a | yes |
| owner | Tag Owner. | `string` | n/a | yes |
| project | Proyecto (minúsculas y números). | `string` | n/a | yes |
| repository | Tag Repository (owner/repo). | `string` | n/a | yes |
| budget\_amount | Presupuesto mensual en USD. null = el del tier. | `number` | `null` | no |
| budget\_contact\_emails | Correos de las alertas del presupuesto. | `list(string)` | `[]` | no |
| container\_app\_environment\_id | Entorno de Container Apps existente (adopción). null = crea el suyo. | `string` | `null` | no |
| expires\_on | Vencimiento de un ambiente efímero (AAAA-MM-DD, tag ExpiresOn). | `string` | `null` | no |
| request\_id | Solicitud de CloudOps Copilot (tag StackRequest). | `string` | `null` | no |
| sql | Base Azure SQL serverless. | `bool` | `false` | no |
| storage | Contenedores y colas del worker. | ```object({ containers = optional(set(string), []) queues = optional(set(string), ["trabajos"]) })``` | `{}` | no |
| tier | S, M o L (ver stack-web-api). | `string` | `"S"` | no |

### Outputs

| Name | Description |
| ---- | ----------- |
| blob\_endpoint | Extremo de blobs del worker. |
| identity\_principal\_id | Principal de la identidad del stack. |
| key\_vault\_uri | Bóveda del stack. |
| resource\_group\_name | Grupo de recursos del stack. |
| tags | Tags del stack. |
<!-- END_TF_DOCS -->
