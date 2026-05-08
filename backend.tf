terraform {
  backend "azurerm" {
    resource_group_name  = "rg-tfstate"
    storage_account_name = "sttfstate18472"
    container_name       = "tfstate"
    
    key = "mssql/default.terraform.tfstate"
  }
}