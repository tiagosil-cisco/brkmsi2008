# =============================================================================
# Module: isis — Local Variables
# =============================================================================
# Loads data sources and builds device-type lookup maps used throughout the
# IS-IS module files.
# backbone_routers_xr/xe are keyed by device name and contain per-router
# IS-IS settings (NET, affinity maps) from backbone.json.
# =============================================================================

locals {
  routers        = jsondecode(file("${path.module}/../../data/routers.json"))
  backbone_links = jsondecode(file("${path.module}/../../data/backbone_links.json"))
  backbone       = jsondecode(file("${path.module}/../../data/backbone.json"))

  # XR routers from backbone.json — includes per-router IS-IS NET and loopback IPs
  backbone_routers_xr = {
    for name, data in jsondecode(file("${path.module}/../../data/backbone.json")).router : name => data
    if data.general.ios_type == "iosxr"
  }

  # XE routers from backbone.json
  backbone_routers_xe = {
    for name, data in jsondecode(file("${path.module}/../../data/backbone.json")).router : name => data
    if data.general.ios_type == "iosxe"
  }

  # Quick lookup map: router name → ios_type (used to filter backbone_links)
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
}