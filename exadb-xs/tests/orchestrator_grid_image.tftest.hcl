mock_provider "oci" {
  mock_data "oci_identity_availability_domains" {
    defaults = { availability_domains = [{ name = "prefix:REGION-AD-2", id = "ad2", compartment_id = "ocid1.tenancy.oc1..test" }] }
  }
  mock_data "oci_database_gi_version_minor_versions" {
    defaults = { gi_minor_versions = [{ version = "23.8.0.25.04", grid_image_id = "ocid1.image.oc1..resolved" }] }
  }
}
run "orchestrator_release_passthrough" {
  providers = { oci = oci }
  command   = plan
  module { source = "./tests/fixtures/orchestrator" }
  variables {
    compartments_dependency = { database = { id = "ocid1.compartment.oc1..test" } }
    network_dependency      = { subnets = { client = { id = "ocid1.subnet.oc1..client" }, backup = { id = "ocid1.subnet.oc1..backup" } } }
    exadb_xs_configuration = {
      default_compartment_id = "database"
      exascale_db_storage_vaults = {
        primary = {
          availability_domain                = "AD-2"
          display_name                       = "orchestrator-vault"
          high_capacity_database_storage_gbs = 1000
        }
      }
      exadb_vm_clusters = { primary = {
        availability_domain          = "AD-2"
        backup_subnet_id             = "backup"
        display_name                 = "gi-resolution"
        exascale_db_storage_vault_id = "ocid1.exascaledbstoragevault.oc1..vault"
        hostname                     = "exaxs01"
        shape                        = "EXADB_XS"
        ssh_public_keys              = ["ssh-rsa test"]
        subnet_id                    = "client"
        node_names                   = ["node-1"]
        node_config = {
          enabled_ecpu_count_per_node              = 8
          total_ecpu_count_per_node                = 8
          vm_file_system_storage_size_gbs_per_node = 220
        }
        gi_version = "23.8.0.25.04"
      } }
      cloud_db_homes_configuration = { home = { display_name = "test-home", db_version = "23.8.0.25.04", vm_cluster_id = "primary" } }
    }
  }
  assert {
    condition     = module.oci_lz_exadb_xs[0].exascale_db_storage_vaults["primary"].availability_domain == "prefix:REGION-AD-2"
    error_message = "The Orchestrator must also forward a local vault short AD to the reusable child."
  }
  assert {
    condition     = module.oci_lz_exadb_xs[0].exadb_vm_clusters["primary"].availability_domain == "prefix:REGION-AD-2"
    error_message = "The Orchestrator must forward the short AD and compartment dependency for resolution."
  }
  assert {
    condition     = module.oci_lz_exadb_xs[0].exadb_vm_clusters["primary"].grid_image_id == "ocid1.image.oc1..resolved"
    error_message = "Orchestrator configuration and dependency forwarding must preserve the image selector."
  }
}
run "orchestrator_ocid_passthrough" {
  providers = { oci = oci }
  command   = plan
  module { source = "./tests/fixtures/orchestrator" }
  variables {
    compartments_dependency = { database = { id = "ocid1.compartment.oc1..test" } }
    network_dependency      = { subnets = { client = { id = "ocid1.subnet.oc1..client" }, backup = { id = "ocid1.subnet.oc1..backup" } } }
    exadb_xs_configuration = {
      default_compartment_id = "database"
      exadb_vm_clusters = { primary = {
        availability_domain          = "test:AD-1"
        backup_subnet_id             = "backup"
        display_name                 = "gi-resolution"
        exascale_db_storage_vault_id = "ocid1.exascaledbstoragevault.oc1..vault"
        hostname                     = "exaxs01"
        shape                        = "EXADB_XS"
        ssh_public_keys              = ["ssh-rsa test"]
        subnet_id                    = "client"
        node_names                   = ["node-1"]
        node_config = {
          enabled_ecpu_count_per_node              = 8
          total_ecpu_count_per_node                = 8
          vm_file_system_storage_size_gbs_per_node = 220
        }
        grid_image_id = "ocid1.image.oc1..direct"
      } }
      cloud_db_homes_configuration = { home = { display_name = "test-home", db_version = "23.8.0.25.04", vm_cluster_id = "primary" } }
    }
  }
  assert {
    condition     = module.oci_lz_exadb_xs[0].exadb_vm_clusters["primary"].grid_image_id == "ocid1.image.oc1..direct"
    error_message = "Orchestrator configuration and dependency forwarding must preserve the image selector."
  }
}
