mock_provider "oci" {
  mock_data "oci_identity_availability_domains" {
    defaults = { availability_domains = [
      { name = "prefix:REGION-AD-2", id = "ad2", compartment_id = "ocid1.tenancy.oc1..test" },
      { name = "prefix:REGION-AD-1", id = "ad1", compartment_id = "ocid1.tenancy.oc1..test" }
    ] }
  }
}
run "short_name" {
  command = plan
  variables {
    compartments_dependency = { database = { id = "ocid1.compartment.oc1..test" } }
    exascale_db_storage_vaults_configuration = {
      default_compartment_id = "database"
      exascale_db_storage_vaults = { primary = {
        availability_domain                = "AD-2"
        display_name                       = "vault"
        high_capacity_database_storage_gbs = 1000
      } }
    }
  }
  assert {
    condition     = oci_database_exascale_db_storage_vault.these["primary"].availability_domain == "prefix:REGION-AD-2"
    error_message = "The provider must receive the full resolved AD."
  }
  assert {
    condition     = length(data.oci_identity_availability_domains.these) == 1
    error_message = "Only short names require an Identity lookup."
  }
}
run "full_name" {
  command = plan
  variables {
    compartments_dependency = { database = { id = "ocid1.compartment.oc1..test" } }
    exascale_db_storage_vaults_configuration = {
      default_compartment_id = "database"
      exascale_db_storage_vaults = { primary = {
        availability_domain                = "prefix:REGION-AD-2"
        display_name                       = "vault"
        high_capacity_database_storage_gbs = 1000
      } }
    }
  }
  assert {
    condition     = oci_database_exascale_db_storage_vault.these["primary"].availability_domain == "prefix:REGION-AD-2"
    error_message = "The provider must receive the full resolved AD."
  }
  assert {
    condition     = length(data.oci_identity_availability_domains.these) == 0
    error_message = "Only short names require an Identity lookup."
  }
}
run "unknown_ad" {
  command = plan
  variables {
    compartments_dependency = { database = { id = "ocid1.compartment.oc1..test" } }
    exascale_db_storage_vaults_configuration = {
      default_compartment_id = "database"
      exascale_db_storage_vaults = { primary = {
        availability_domain                = "AD-9"
        display_name                       = "vault"
        high_capacity_database_storage_gbs = 1000
      } }
    }
  }
  expect_failures = [data.oci_identity_availability_domains.these["primary"]]
}
run "ambiguous_ad" {
  command = plan
  variables {
    compartments_dependency = { database = { id = "ocid1.compartment.oc1..test" } }
    exascale_db_storage_vaults_configuration = {
      default_compartment_id = "database"
      exascale_db_storage_vaults = { primary = {
        availability_domain                = "AD-2"
        display_name                       = "vault"
        high_capacity_database_storage_gbs = 1000
      } }
    }
  }
  override_data {
    target = data.oci_identity_availability_domains.these["primary"]
    values = { availability_domains = [
      { name = "prefix:REGION-AD-2", id = "ad2", compartment_id = "ocid1.tenancy.oc1..test" },
      { name = "other:REGION-AD-2", id = "other2", compartment_id = "ocid1.tenancy.oc1..test" }
    ] }
  }
  expect_failures = [data.oci_identity_availability_domains.these["primary"]]
}
run "null_ad" {
  command = plan
  variables {
    compartments_dependency = { database = { id = "ocid1.compartment.oc1..test" } }
    exascale_db_storage_vaults_configuration = {
      default_compartment_id = "database"
      exascale_db_storage_vaults = { primary = {
        availability_domain                = null
        display_name                       = "vault"
        high_capacity_database_storage_gbs = 1000
      } }
    }
  }
  expect_failures = [var.exascale_db_storage_vaults_configuration]
}
run "blank_ad" {
  command = plan
  variables {
    compartments_dependency = { database = { id = "ocid1.compartment.oc1..test" } }
    exascale_db_storage_vaults_configuration = {
      default_compartment_id = "database"
      exascale_db_storage_vaults = { primary = {
        availability_domain                = ""
        display_name                       = "vault"
        high_capacity_database_storage_gbs = 1000
      } }
    }
  }
  expect_failures = [var.exascale_db_storage_vaults_configuration]
}
run "invalid_ad" {
  command = plan
  variables {
    compartments_dependency = { database = { id = "ocid1.compartment.oc1..test" } }
    exascale_db_storage_vaults_configuration = {
      default_compartment_id = "database"
      exascale_db_storage_vaults = { primary = {
        availability_domain                = "AD-0"
        display_name                       = "vault"
        high_capacity_database_storage_gbs = 1000
      } }
    }
  }
  expect_failures = [var.exascale_db_storage_vaults_configuration]
}
