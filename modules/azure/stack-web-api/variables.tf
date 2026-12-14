variable "project" {
  description = "Proyecto (minúsculas y números): va en los nombres y en la tag Project."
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
  description = "Nombre del stack (3 a 10 minúsculas o números): instancia en los nombres de sus recursos."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9]{2,9}$", var.name))
    error_message = "name: de 3 a 10 minúsculas o números, empieza por letra."
  }
}

variable "tier" {
  description = "S (escala a cero, gratis o casi), M (siempre encendido) o L (alta disponibilidad). Decide CPU, réplicas, base, retención y presupuesto."
  type        = string
  default     = "S"

  validation {
    condition     = contains(["S", "M", "L"], var.tier)
    error_message = "tier debe ser S, M o L."
  }
}

variable "apps" {
  description = "Container Apps del stack: nombre corto => imagen inicial y puerto. Sin apps, el stack es solo de jobs (worker)."
  type = map(object({
    image       = optional(string, "mcr.microsoft.com/k8se/quickstart:latest")
    target_port = optional(number, 80)
    external    = optional(bool, true)
  }))
  default = { api = {} }
}

variable "jobs" {
  description = "Container App Jobs programados: nombre corto => cron, imagen y comando."
  type = map(object({
    cron    = string
    image   = optional(string, "mcr.microsoft.com/k8se/quickstart-jobs:latest")
    command = optional(list(string), [])
  }))
  default = {}
}

variable "sql" {
  description = "Base Azure SQL serverless (la identidad del stack es su administrador de Entra)."
  type        = bool
  default     = false
}

variable "storage" {
  description = "Cuenta de storage del stack con sus contenedores y colas (la identidad lee y escribe)."
  type = object({
    containers = optional(set(string), [])
    queues     = optional(set(string), [])
  })
  default = null
}

variable "container_app_environment_id" {
  description = "Entorno de Container Apps existente (adopción). null = el stack crea el suyo con su Log Analytics."
  type        = string
  default     = null
}

variable "budget_amount" {
  description = "Presupuesto mensual en USD. null = el del tier (S 10, M 100, L 400)."
  type        = number
  default     = null
}

variable "budget_contact_emails" {
  description = "Correos que reciben las alertas del presupuesto."
  type        = list(string)
  default     = []
}

variable "owner" {
  description = "Tag Owner: correo de quien pidió el stack o del responsable del proyecto."
  type        = string
}

variable "repository" {
  description = "Tag Repository: repositorio que contiene este código (owner/repo)."
  type        = string
}

variable "request_id" {
  description = "Número de la solicitud de CloudOps Copilot (tag StackRequest): con él la plataforma verifica que el stack existe."
  type        = string
  default     = null
}

variable "expires_on" {
  description = "Fecha (AAAA-MM-DD) en que vence un ambiente efímero (tag ExpiresOn); la plataforma propone su baja ese día."
  type        = string
  default     = null

  validation {
    condition     = var.expires_on == null || can(regex("^\\d{4}-\\d{2}-\\d{2}$", var.expires_on))
    error_message = "expires_on: AAAA-MM-DD."
  }
}

variable "stack_type" {
  description = "Valor de la tag Stack (lo fijan los módulos que envuelven a este: stack-worker, stack-web-completa)."
  type        = string
  default     = "web-api"
}
