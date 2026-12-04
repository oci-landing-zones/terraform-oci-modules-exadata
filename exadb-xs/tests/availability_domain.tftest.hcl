run "short_vault_and_cluster_same_key" {
  command = plan
  variables {
    compartments_dependency = { database = { id = "ocid1.compartment.oc1..test" } }
    network_dependency      = { subnets = { client = { id = "ocid1.subnet.oc1..client" }, backup = { id = "ocid1.subnet.oc1..backup" } } }
    exadb_xs_configuration = {
      default_compartment_id = "database"
      exascale_db_storage_vaults = { primary = {
        availability_domain                = "AD-2"
        display_name                       = "vault"
        high_capacity_database_storage_gbs = 1000
      } }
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
        grid_image_id = "ocid1.image.oc1..direct"
      } }
    }
  }
  assert {
    condition     = length(data.oci_identity_availability_domains.these) == 2
    error_message = "Cluster and vault keys must be namespaced to avoid collisions."
  }
  assert {
    condition     = module.exascale_db_storage_vault.exascale_db_storage_vaults["primary"].availability_domain == oci_database_exadb_vm_cluster.these["primary"].availability_domain
    error_message = "Both independent AD lookups must resolve the requested short name."
  }
}
mock_provider "oci" {
  mock_data "oci_identity_availability_domains" {
    defaults = { availability_domains = [
      { name = "prefix:REGION-AD-2", id = "ad2", compartment_id = "ocid1.tenancy.oc1..test" },
      { name = "prefix:REGION-AD-1", id = "ad1", compartment_id = "ocid1.tenancy.oc1..test" }
    ] }
  }
  mock_data "oci_database_gi_version_minor_versions" {
    defaults = { gi_minor_versions = [{ version = "23.8.0.25.04", grid_image_id = "ocid1.image.oc1..resolved" }] }
  }
}

run "short_cluster_and_gi" {
  command = plan
  variables {
    compartments_dependency = { database = { id = "ocid1.compartment.oc1..test" } }
    network_dependency      = { subnets = { client = { id = "ocid1.subnet.oc1..client" }, backup = { id = "ocid1.subnet.oc1..backup" } } }
    exadb_xs_configuration = { default_compartment_id = "database"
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
    }
  }
  assert {
    condition     = oci_database_exadb_vm_cluster.these["primary"].availability_domain == "prefix:REGION-AD-2"
    error_message = "The cluster must receive the full AD name, independent of list order."
  }
  assert {
    condition     = data.oci_database_gi_version_minor_versions.these["primary"].availability_domain == oci_database_exadb_vm_cluster.these["primary"].availability_domain
    error_message = "GI lookup and cluster creation must use the same resolved AD."
  }
}

run "full_cluster" {
  command = plan
  variables {
    compartments_dependency = { database = { id = "ocid1.compartment.oc1..test" } }
    network_dependency      = { subnets = { client = { id = "ocid1.subnet.oc1..client" }, backup = { id = "ocid1.subnet.oc1..backup" } } }
    exadb_xs_configuration = { default_compartment_id = "database"
      exadb_vm_clusters = { primary = {
        availability_domain          = "prefix:REGION-AD-2"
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
    }
  }
  assert {
    condition     = oci_database_exadb_vm_cluster.these["primary"].availability_domain == "prefix:REGION-AD-2"
    error_message = "The cluster must receive the full AD name, independent of list order."
  }
  assert {
    condition     = length(data.oci_identity_availability_domains.these) == 0
    error_message = "Full AD names must not query Identity."
  }
}

run "unknown_short_ad" {
  command = plan
  variables {
    compartments_dependency = { database = { id = "ocid1.compartment.oc1..test" } }
    network_dependency      = { subnets = { client = { id = "ocid1.subnet.oc1..client" }, backup = { id = "ocid1.subnet.oc1..backup" } } }
    exadb_xs_configuration = { default_compartment_id = "database"
      exadb_vm_clusters = { primary = {
        availability_domain          = "AD-9"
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
    }
  }
  expect_failures = [data.oci_identity_availability_domains.these["cluster/primary"]]
}

run "ambiguous_short_ad" {
  command = plan
  variables {
    compartments_dependency = { database = { id = "ocid1.compartment.oc1..test" } }
    network_dependency      = { subnets = { client = { id = "ocid1.subnet.oc1..client" }, backup = { id = "ocid1.subnet.oc1..backup" } } }
    exadb_xs_configuration = { default_compartment_id = "database"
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
        grid_image_id = "ocid1.image.oc1..direct"
      } }
    }
  }
  override_data {
    target = data.oci_identity_availability_domains.these["cluster/primary"]
    values = { availability_domains = [
      { name = "prefix:REGION-AD-2", id = "ad2", compartment_id = "ocid1.tenancy.oc1..test" },
      { name = "other:REGION-AD-2", id = "other2", compartment_id = "ocid1.tenancy.oc1..test" }
    ] }
  }
  expect_failures = [data.oci_identity_availability_domains.these["cluster/primary"]]
}

run "blank_ad" {
  command = plan
  variables {
    compartments_dependency = { database = { id = "ocid1.compartment.oc1..test" } }
    network_dependency      = { subnets = { client = { id = "ocid1.subnet.oc1..client" }, backup = { id = "ocid1.subnet.oc1..backup" } } }
    exadb_xs_configuration = { default_compartment_id = "database"
      exadb_vm_clusters = { primary = {
        availability_domain          = ""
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
    }
  }
  expect_failures = [var.exadb_xs_configuration]
}

run "null_ad" {
  command = plan
  variables {
    compartments_dependency = { database = { id = "ocid1.compartment.oc1..test" } }
    network_dependency      = { subnets = { client = { id = "ocid1.subnet.oc1..client" }, backup = { id = "ocid1.subnet.oc1..backup" } } }
    exadb_xs_configuration = { default_compartment_id = "database"
      exadb_vm_clusters = { primary = {
        availability_domain          = null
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
    }
  }
  expect_failures = [var.exadb_xs_configuration]
}

run "invalid_short_ad" {
  command = plan
  variables {
    compartments_dependency = { database = { id = "ocid1.compartment.oc1..test" } }
    network_dependency      = { subnets = { client = { id = "ocid1.subnet.oc1..client" }, backup = { id = "ocid1.subnet.oc1..backup" } } }
    exadb_xs_configuration = { default_compartment_id = "database"
      exadb_vm_clusters = { primary = {
        availability_domain          = "AD-0"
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
    }
  }
  expect_failures = [var.exadb_xs_configuration]
}

run "whitespace_ad" {
  command = plan
  variables {
    compartments_dependency = { database = { id = "ocid1.compartment.oc1..test" } }
    network_dependency      = { subnets = { client = { id = "ocid1.subnet.oc1..client" }, backup = { id = "ocid1.subnet.oc1..backup" } } }
    exadb_xs_configuration = { default_compartment_id = "database"
      exadb_vm_clusters = { primary = {
        availability_domain          = " AD-2"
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
    }
  }
  expect_failures = [var.exadb_xs_configuration]
}

run "incomplete_name" {
  command = plan
  variables {
    compartments_dependency = { database = { id = "ocid1.compartment.oc1..test" } }
    network_dependency      = { subnets = { client = { id = "ocid1.subnet.oc1..client" }, backup = { id = "ocid1.subnet.oc1..backup" } } }
    exadb_xs_configuration = { default_compartment_id = "database"
      exadb_vm_clusters = { primary = {
        availability_domain          = "REGION-AD-2"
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
    }
  }
  expect_failures = [var.exadb_xs_configuration]
}

run "short_local_vault" {
  command = plan
  variables {
    compartments_dependency = { database = { id = "ocid1.compartment.oc1..test" } }
    network_dependency      = { subnets = { client = { id = "ocid1.subnet.oc1..client" }, backup = { id = "ocid1.subnet.oc1..backup" } } }
    exadb_xs_configuration = { default_compartment_id = "database"
      exascale_db_storage_vaults = { primary = {
        availability_domain                = "AD-2"
        display_name                       = "vault"
        high_capacity_database_storage_gbs = 1000
      } }
    }
  }
  assert {
    condition     = module.exascale_db_storage_vault.exascale_db_storage_vaults["primary"].availability_domain == "prefix:REGION-AD-2"
    error_message = "The reusable vault child must receive the full resolved AD."
  }
}
