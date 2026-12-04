# Module tests

`storage_vault.tftest.hcl` is a mocked Terraform suite. It proves local vault
creation and fail-fast capacity/dependency rules without OCI credentials or an
OCI apply. The suite needs Terraform 1.7 or later to support `mock_provider`.

Authenticated OCI tests remain necessary for Dedicated Infrastructure maximum
capacity, service quotas, policy permissions, vault lifecycle operations, and
consumer VM Cluster compatibility.
# Availability domain tests

`availability_domain.tftest.hcl` verifies direct standalone short-name
resolution, full-name passthrough without another query, list-order
independence, unknown/ambiguous matches, and null/blank/invalid values.
