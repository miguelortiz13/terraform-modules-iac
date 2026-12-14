# Stack worker (plan 14): jobs programados con su storage y cola, sin apps con endpoint. Es un web-api sin apps.
module "stack" {
  source = "../stack-web-api"

  project                      = var.project
  environment                  = var.environment
  location                     = var.location
  name                         = var.name
  tier                         = var.tier
  sql                          = var.sql
  container_app_environment_id = var.container_app_environment_id
  budget_amount                = var.budget_amount
  budget_contact_emails        = var.budget_contact_emails
  owner                        = var.owner
  repository                   = var.repository
  request_id                   = var.request_id
  expires_on                   = var.expires_on
  stack_type                   = "worker"
  apps                         = {}
  jobs                         = var.jobs
  storage                      = var.storage
}
