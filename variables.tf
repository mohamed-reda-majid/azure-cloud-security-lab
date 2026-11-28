variable "subscription_id" {
  description = "Azure for Students subscription ID. Supply locally; do not commit your terraform.tfvars."
  type        = string
}

variable "resource_group_name" {
  description = "Name of the EXISTING Azure resource group. Terraform does not create or manage this group."
  type        = string
  default     = "rg-majid-cloudsec-lab"
}
