# Copyright (c) 2026, Oracle and/or its affiliates. All rights reserved.
# Licensed under the Universal Permissive License v 1.0 as shown at https://oss.oracle.com/licenses/upl.

locals {
  # Namespaced keys avoid collisions between a vault and a cluster with the
  # same caller key. Resolve compartments without depending on either resource.
  availability_domain_inputs = merge(
    { for key, cluster in local.vm_clusters_input : "cluster/${key}" => cluster },
    { for key, vault in local.storage_vaults_input : "vault/${key}" => vault }
  )
  short_availability_domain_inputs = {
    for key, resource in local.availability_domain_inputs : key => {
      short_name = resource.availability_domain
      compartment_id = can(regex("^ocid1\\.", coalesce(resource.compartment_id, local.default_compartment_id, ""))) ? coalesce(resource.compartment_id, local.default_compartment_id) : try(
        local.compartments_input[coalesce(resource.compartment_id, local.default_compartment_id, "")].id, null
      )
    } if can(regex("^AD-[1-9][0-9]*$", resource.availability_domain))
  }
  availability_domains = {
    for key, resource in local.availability_domain_inputs : key => (
      contains(keys(local.short_availability_domain_inputs), key) ? try(one([
        for ad in data.oci_identity_availability_domains.these[key].availability_domains : ad.name
        if endswith(ad.name, "-${resource.availability_domain}")
      ]), null) : resource.availability_domain
    )
  }
}

data "oci_identity_availability_domains" "these" {
  for_each       = local.short_availability_domain_inputs
  compartment_id = each.value.compartment_id

  lifecycle {
    precondition {
      condition     = each.value.compartment_id != null && can(regex("^ocid1\\.(compartment|tenancy)\\.", each.value.compartment_id))
      error_message = "${each.key}: resolving a short AD requires a compartment/tenancy OCID or a valid compartments_dependency key."
    }
    postcondition {
      condition = length([
        for ad in self.availability_domains : ad.name
        if endswith(ad.name, "-${each.value.short_name}")
      ]) == 1
      error_message = "${each.key}: ${each.value.short_name} must match exactly one full availability-domain name returned by OCI in this region."
    }
  }
}
