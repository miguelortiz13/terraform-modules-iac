variable "project" {
  description = "Proyecto (minúsculas y números)."
  type        = string
}

variable "environment" {
  description = "Entorno: dev, qa, prod o lab."
  type        = string
}

variable "location" {
  description = "Región de Azure."
  type        = string
}

variable "name" {
  description = "Nombre del stack (3 a 10 minúsculas o números)."
  type        = string
}

variable "tier" {
  description = "S, M o L (ver stack-web-api)."
  type        = string
  default     = "S"
}

variable "sql" {
  description = "Base Azure SQL serverless."
  type        = bool
  default     = false
}

variable "container_app_environment_id" {
  description = "Entorno de Container Apps existente (adopción). null = crea el suyo."
  type        = string
  default     = null
}

variable "budget_amount" {
  description = "Presupuesto mensual en USD. null = el del tier."
  type        = number
  default     = null
}

variable "budget_contact_emails" {
  description = "Correos de las alertas del presupuesto."
  type        = list(string)
  default     = []
}

variable "owner" {
  description = "Tag Owner."
  type        = string
}

variable "repository" {
  description = "Tag Repository (owner/repo)."
  type        = string
}

variable "request_id" {
  description = "Solicitud de CloudOps Copilot (tag StackRequest)."
  type        = string
  default     = null
}

variable "expires_on" {
  description = "Vencimiento de un ambiente efímero (AAAA-MM-DD, tag ExpiresOn)."
  type        = string
  default     = null
}

variable "jobs" {
  description = "Jobs programados (al menos uno): nombre corto => cron, imagen y comando."
  type = map(object({
    cron    = string
    image   = optional(string, "mcr.microsoft.com/k8se/quickstart-jobs:latest")
    command = optional(list(string), [])
  }))

  validation {
    condition     = length(var.jobs) > 0
    error_message = "Un worker tiene al menos un job."
  }
}

variable "storage" {
  description = "Contenedores y colas del worker."
  type = object({
    containers = optional(set(string), [])
    queues     = optional(set(string), ["trabajos"])
  })
  default = {}
}
