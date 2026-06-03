# =============================================================================
# Module: p2p_links — Local Variables
# =============================================================================
# Loads the device inventory and link definitions then builds lookup helpers
# so interface resources can filter to the correct provider (XR vs XE)
# without duplicating the device-type logic in every resource block.
# =============================================================================

locals {
  routers        = jsondecode(file("${path.module}/../../data/routers.json"))
  backbone_links = jsondecode(file("${path.module}/../../data/backbone_links.json"))
  general        = jsondecode(file("${path.module}/../../data/general.json"))

  # Map of router name → ios_type used in for_each filter expressions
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