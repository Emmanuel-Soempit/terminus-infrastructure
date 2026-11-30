resource "azurerm_resource_group" "main" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags

  lifecycle {
    precondition {
      condition     = var.environment == terraform.workspace
      error_message = "var.environment (${var.environment}) must match terraform.workspace (${terraform.workspace}). Select the workspace first: terraform workspace select ${var.environment}"
    }
  }
}
