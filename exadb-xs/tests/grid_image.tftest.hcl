mock_provider "oci" {
  mock_data "oci_database_gi_version_minor_versions" {
    defaults = {
      gi_minor_versions = [
        { version = "23.8.0.25.04", grid_image_id = "ocid1.image.oc1..resolved" },
        { version = "23.7.0.25.01", grid_image_id = "ocid1.image.oc1..older" }
      ]
    }
  }
}

run "exact_release" {
  command = plan

  assert {
    condition = (
      data.oci_database_gi_version_minor_versions.these["primary"].version == "23.0.0.0" &&
      data.oci_database_gi_version_minor_versions.these["primary"].compartment_id == "ocid1.compartment.oc1..test" &&
      data.oci_database_gi_version_minor_versions.these["primary"].availability_domain == "test:AD-1" &&
      data.oci_database_gi_version_minor_versions.these["primary"].shape == "EXADB_XS" &&
      data.oci_database_gi_version_minor_versions.these["primary"].shape_family == "EXADB_XS" &&
      data.oci_database_gi_version_minor_versions.these["primary"].is_gi_version_for_provisioning
    )
    error_message = "GI catalog lookup must use the resolved compartment, AD, shape, XS family and provisioning flag."
  }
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
        gi_version = "23.8.0.25.04"
      } }
    }
  }
  assert {
    condition     = oci_database_exadb_vm_cluster.these["primary"].grid_image_id == "ocid1.image.oc1..resolved"
    error_message = "The exact release or direct OCID must select the expected image."
  }
  assert {
    condition     = length(data.oci_database_gi_version_minor_versions.these) == 1
    error_message = "Only release-based clusters may query the GI catalog."
  }
}
run "direct_ocid" {
  command = plan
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
    }
  }
  assert {
    condition     = oci_database_exadb_vm_cluster.these["primary"].grid_image_id == "ocid1.image.oc1..direct"
    error_message = "The exact release or direct OCID must select the expected image."
  }
  assert {
    condition     = length(data.oci_database_gi_version_minor_versions.these) == 0
    error_message = "Only release-based clusters may query the GI catalog."
  }
}

run "both_inputs" {
  command = plan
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
        gi_version    = "23.8.0.25.04"
      } }
    }
  }
  expect_failures = [var.exadb_xs_configuration]
}

run "neither_input" {
  command = plan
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

      } }
    }
  }
  expect_failures = [var.exadb_xs_configuration]
}

run "blank_release" {
  command = plan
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
        gi_version = ""
      } }
    }
  }
  expect_failures = [var.exadb_xs_configuration]
}

run "marketing_release" {
  command = plan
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
        gi_version = "26ai"
      } }
    }
  }
  expect_failures = [var.exadb_xs_configuration]
}

run "prefix_release" {
  command = plan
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
        gi_version = "23.8"
      } }
    }
  }
  expect_failures = [var.exadb_xs_configuration]
}

run "blank_ocid" {
  command = plan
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
        grid_image_id = " "
      } }
    }
  }
  expect_failures = [var.exadb_xs_configuration]
}

run "missing_release" {
  command = plan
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
        gi_version = "23.9.0.25.07"
      } }
    }
  }
  expect_failures = [oci_database_exadb_vm_cluster.these["primary"]]
}

run "ambiguous_release" {
  command = plan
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
        gi_version = "23.8.0.25.04"
      } }
    }
  }
  override_data {
    target = data.oci_database_gi_version_minor_versions.these["primary"]
    values = { gi_minor_versions = [
      { version = "23.8.0.25.04", grid_image_id = "ocid1.image.oc1..resolved" },
      { version = "23.8.0.25.04", grid_image_id = "ocid1.image.oc1..different" }
    ] }
  }
  expect_failures = [oci_database_exadb_vm_cluster.these["primary"]]
}

run "duplicate_same_image" {
  command = plan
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
        gi_version = "23.8.0.25.04"
      } }
    }
  }
  override_data {
    target = data.oci_database_gi_version_minor_versions.these["primary"]
    values = { gi_minor_versions = [
      { version = "23.8.0.25.04", grid_image_id = "ocid1.image.oc1..resolved" },
      { version = "23.8.0.25.04", grid_image_id = "ocid1.image.oc1..resolved" }
    ] }
  }
  assert {
    condition     = oci_database_exadb_vm_cluster.these["primary"].grid_image_id == "ocid1.image.oc1..resolved"
    error_message = "The exact release or direct OCID must select the expected image."
  }
  assert {
    condition     = length(data.oci_database_gi_version_minor_versions.these) == 1
    error_message = "Only release-based clusters may query the GI catalog."
  }
}
