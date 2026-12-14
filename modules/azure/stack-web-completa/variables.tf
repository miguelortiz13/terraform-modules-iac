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

variable "apps" {
  description = "Container Apps del API (ver stack-web-api)."
  type = map(object({
    image       = optional(string, "mcr.microsoft.com/k8se/quickstart:latest")
    target_port = optional(number, 80)
    external    = optional(bool, true)
  }))
  default = { api = {} }
}

variable "storage" {
  description = "Storage del stack (ver stack-web-api)."
  type = object({
    containers = optional(set(string), [])
    queues     = optional(set(string), [])
  })
  default = null
}

variable "web_location" {
  description = "Región de la Static Web App (solo algunas la ofrecen)."
  type        = string
  default     = "eastus2"
}
