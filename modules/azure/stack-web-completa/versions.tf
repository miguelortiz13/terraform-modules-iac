terraform {
  required_version = ">= 1.9.0"

  # tflint-ignore: terraform_unused_required_providers # el envoltorio no crea recursos: el proveedor lo usan sus módulos (y las pruebas lo simulan)
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 5.0, < 6.0"
    }
  }
}
