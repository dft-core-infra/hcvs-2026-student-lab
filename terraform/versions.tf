terraform {
  required_version = ">= 1.9"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}

  # Optional — defaults to the lab subscription (same for every participant,
  # handed out by the organisers). Participants sign in with their own account.
  subscription_id = var.subscription_id
}