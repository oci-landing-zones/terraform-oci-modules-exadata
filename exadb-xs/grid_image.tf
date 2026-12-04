# Copyright (c) 2026, Oracle and/or its affiliates. All rights reserved.
# Licensed under the Universal Permissive License v 1.0 as shown at https://oss.oracle.com/licenses/upl.

# Only version-based inputs query OCI. Keep these keys tied to caller cluster
# keys; the resolved compartment may remain unknown until an earlier module runs.
data "oci_database_gi_version_minor_versions" "these" {
  for_each = {
    for key, cluster in local.vm_clusters_input : key => cluster
    if cluster.gi_version != null
  }

  version                        = "${split(".", each.value.gi_version)[0]}.0.0.0"
  compartment_id                 = local.vm_clusters[each.key].compartment_id
  availability_domain            = local.availability_domains["cluster/${each.key}"]
  shape                          = each.value.shape
  shape_family                   = "EXADB_XS"
  is_gi_version_for_provisioning = true
}

locals {
  grid_image_ids = {
    for key, result in data.oci_database_gi_version_minor_versions.these : key => distinct([
      for image in result.gi_minor_versions : image.grid_image_id
      if image.version == local.vm_clusters_input[key].gi_version && try(trimspace(image.grid_image_id) != "", false)
    ])
  }
}
