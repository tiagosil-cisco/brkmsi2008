# =============================================================================
# Module: srv6 — Variables and Local Variables
# =============================================================================
# isis_process_id_by_device is passed from the isis module output to avoid
# re-reading backbone.json for process IDs — keeps the data source of truth
# in one place and ensures correct ordering between modules.
#
# locators_by_device_xr/xe flatten the per-router SRv6 locator map from
# backbone.json into a list-of-objects form that the resource for_each can
# iterate, merging the locator name into the data object.
#
# routers_pce filters devices with role=pce — typically the Route Reflectors
# that also act as Path Computation Elements.
# routers_pe_xr/xe filter PE devices by platform for PCC configuration.
# =============================================================================

# Process ID map received from the isis module output
variable "isis_process_id_by_device" {
  type = map(string)
}

locals {
  routers        = jsondecode(file("${path.module}/../../data/routers.json"))
  backbone_links = jsondecode(file("${path.module}/../../data/backbone_links.json"))
  backbone       = jsondecode(file("${path.module}/../../data/backbone.json"))
  backbone_routers_xr = {
    for name, data in jsondecode(file("${path.module}/../../data/backbone.json")).router : name => data
    if data.general.ios_type == "iosxr"
  }
  backbone_routers_xe = {
    for name, data in jsondecode(file("${path.module}/../../data/backbone.json")).router : name => data
    if data.general.ios_type == "iosxe"
  }


  router_ios_type_by_name = {
    for router in local.routers : router.name => lower(try(router.ios_type, ""))
  }

  routers_xr = [
    for router in local.routers : router
    if lower(try(router.ios_type, "")) == "iosxr"
  ]

  routers_xe = [
    for router in local.routers : router
    if lower(try(router.ios_type, "")) == "iosxe"
  ]

  # PCE-role devices — used to configure the PCE process in srv6_400_pce.tf
  routers_pce = {
    for name, data in jsondecode(file("${path.module}/../../data/backbone.json")).router : name => data
    if lower(try(data.general.role, "")) == "pce"
  }

  routers_pe_xr = {
    for name, data in jsondecode(file("${path.module}/../../data/backbone.json")).router : name => data
    if lower(try(data.general.role, "")) == "pe" && lower(try(data.general.ios_type, "")) == "iosxr"
  }



  routers_pe_xe = {
    for name, data in jsondecode(file("${path.module}/../../data/backbone.json")).router : name => data
    if lower(try(data.general.role, "")) == "pe" && lower(try(data.general.ios_type, "")) == "iosxe"
  }

  nodes = local.backbone.router

  # Per-device list of SRv6 locators (flattened from backbone.json srv6.locators map)
  # algorithm=0 entries use the default algo and must omit the algorithm field
  locators_by_device_xr = {
    for node_name, node_data in local.backbone_routers_xr : node_name => [
      for locator_name, locator_data in try(node_data.srv6.locators, {}) : merge(
        { name = locator_name },
        locator_data
      )
    ]
  }

  locators_by_device_xe = {
    for node_name, node_data in local.backbone_routers_xe : node_name => [
      for locator_name, locator_data in try(node_data.srv6.locators, {}) : merge(
        { name = locator_name },
        locator_data
      )
    ]
  }

}