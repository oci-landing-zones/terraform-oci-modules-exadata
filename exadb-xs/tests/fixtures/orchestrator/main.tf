# Mirrors the exadbxs-v1 Orchestrator call (c3316c4).
# Only the source and unrelated ZPR prerequisite are replaced for local tests.
terraform {
  required_providers {
    oci = {
      source  = "oracle/oci"
      version = ">= 8.0.0"
    }
  }
}
variable "exadb_xs_configuration" {
  type    = any
  default = null
}
variable "compartments_dependency" {
  type    = any
  default = null
}
variable "network_dependency" {
  type    = any
  default = null
}
locals {
  compartments_dependency     = var.compartments_dependency
  network_dependency          = var.network_dependency
  subscription_dependency     = null
  exadb_xs_dependency         = null
  kms_dependency              = null
  recovery_service_dependency = null
}
module "oci_lz_exadb_xs" {
  count                             = var.exadb_xs_configuration != null ? 1 : 0
  source                            = "../../.."
  exadb_xs_configuration            = var.exadb_xs_configuration
  cloud_db_homes_configuration      = try(var.exadb_xs_configuration.cloud_db_homes_configuration, null)
  databases_configuration           = try(var.exadb_xs_configuration.databases_configuration, null)
  pluggable_databases_configuration = try(var.exadb_xs_configuration.pluggable_databases_configuration, null)
  compartments_dependency           = local.compartments_dependency
  subscription_dependency           = local.subscription_dependency
  network_dependency                = local.network_dependency
  exadb_xs_dependency               = local.exadb_xs_dependency
  kms_dependency                    = local.kms_dependency
  recovery_service_dependency       = local.recovery_service_dependency
}
