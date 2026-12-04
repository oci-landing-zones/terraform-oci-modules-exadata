# Copyright (c) 2026, Oracle and/or its affiliates. All rights reserved.
# Licensed under the Universal Permissive License v 1.0 as shown at https://oss.oracle.com/licenses/upl.

# Already resolved full names pass through without another Identity lookup.
data "oci_identity_availability_domains" "these" {
  for_each = {
    for key, vault in local.storage_vaults : key => vault
    if can(regex("^AD-[1-9][0-9]*$", vault.availability_domain))
  }
  compartment_id = each.value.compartment_id

  lifecycle {
    precondition {
      condition     = each.value.compartment_id != null && can(regex("^ocid1\\.(compartment|tenancy)\\.", each.value.compartment_id))
      error_message = "Vault ${each.key}: resolving a short AD requires a compartment/tenancy OCID or a valid compartments_dependency key."
    }
    postcondition {
      condition = length([
        for ad in self.availability_domains : ad.name
        if endswith(ad.name, "-${each.value.availability_domain}")
      ]) == 1
      error_message = "Vault ${each.key}: ${each.value.availability_domain} must match exactly one full AD name returned by OCI in this region."
    }
  }
}

locals {
  availability_domains = {
    for key, vault in local.storage_vaults : key => (
      contains(keys(data.oci_identity_availability_domains.these), key) ? try(one([
        for ad in data.oci_identity_availability_domains.these[key].availability_domains : ad.name
        if endswith(ad.name, "-${vault.availability_domain}")
      ]), null) : vault.availability_domain
    )
  }
}
