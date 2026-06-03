
# =============================================================================
# Module: bgp — Local Variables
# =============================================================================
# Builds role-based device maps used to target the right routers for each
# BGP resource. Roles are defined per-router in backbone.json (general.role).
#   routers_pe_xr/xe — Provider Edge routers that peer with the RR
#   routers_rr_xr    — Route Reflectors that reflect VPNv4/v6 to PEs
# ASN and other global BGP settings come from backbone.json general.bgp.
# =============================================================================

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

  routers_pce = {
    for name, data in jsondecode(file("${path.module}/../../data/backbone.json")).router : name => data
    if lower(try(data.general.role, "")) == "pce"
  }

  routers_pe_xr = {
    for name, data in jsondecode(file("${path.module}/../../data/backbone.json")).router : name => data
    if lower(try(data.general.role, "")) == "pe" && lower(try(data.general.ios_type, "")) == "iosxr"
  }
  routers_rr_xr = {
    for name, data in jsondecode(file("${path.module}/../../data/backbone.json")).router : name => data
    if lower(try(data.general.role, "")) == "rr" && lower(try(data.general.ios_type, "")) == "iosxr"
  }



  routers_pe_xe = {
    for name, data in jsondecode(file("${path.module}/../../data/backbone.json")).router : name => data
    if lower(try(data.general.role, "")) == "pe" && lower(try(data.general.ios_type, "")) == "iosxe"
  }

  nodes = local.backbone.router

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