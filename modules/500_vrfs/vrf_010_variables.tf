
# =============================================================================
# Module: vrfs — Local Variables
# =============================================================================
# Reads L3VPN service definitions from l3vpn_services.json and flattens them
# into per-resource lookup maps:
#
#   service_nodes_pe_xr_by_key — one entry per (VRF, XR PE router) pair;
#     drives VRF creation and BGP VRF config; key = "<vrf>-<router>"
#
#   service_nodes_pe_xe_by_key — same for XE PE routers
#
#   service_links_pe_xr_by_key — one entry per (VRF, XR PE router, link);
#     drives CE-facing interface and BGP neighbor config;
#     key = "<vrf>-<router>-<link name>"
#
# Loopback and Ethernet links are differentiated by interface_type so the
# correct resource type can be used in vrf_200_interfaces.tf.
# remote_as=null means the link has no BGP CE neighbor and is skipped in
# the BGP VRF and neighbor AF resources.
# =============================================================================

locals {
  routers        = jsondecode(file("${path.module}/../../data/routers.json"))
  backbone_links = jsondecode(file("${path.module}/../../data/backbone_links.json"))
  l3vpn_services = jsondecode(file("${path.module}/../../data/l3vpn_services.json"))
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

  service_nodes_pe_xr_by_key = {
    for node in flatten([
      for service in try(local.l3vpn_services.vrfs, []) : [
        for service_node in try(service.nodes, []) : {
          key                    = "${service.vrf}-${service_node.router}"
          router                 = service_node.router
          vrf                    = service.vrf
          bgp_as                 = local.backbone.general.bgp.as_number
          srv6_locator           = try(service_node.srv6_locator, null)
          redistribute_connected = try(service_node.redistribute_connected, null)
          rt_asn2_index          = service.rt_asn2_index
        }
      ]
    ]) : node.key => node
    if contains(keys(local.routers_pe_xr), node.router)
  }

  service_nodes_pe_xe_by_key = {
    for node in flatten([
      for service in try(local.l3vpn_services.vrfs, []) : [
        for service_node in try(service.nodes, []) : {
          key           = "${service.vrf}-${service_node.router}"
          router        = service_node.router
          vrf           = service.vrf
          bgp_as        = local.backbone.general.bgp.as_number
          rt_asn2_index = service.rt_asn2_index
        }
      ]
    ]) : node.key => node
    if contains(keys(local.routers_pe_xe), node.router)
  }

  service_links_pe_xr_by_key = {
    for link in flatten([
      for service in try(local.l3vpn_services.vrfs, []) : [
        for service_node in try(service.nodes, []) : [
          for service_link in try(service_node.links, []) : {
            key             = "${service.vrf}-${service_node.router}-${service_link.name}"
            router          = service_node.router
            vrf             = service.vrf
            name            = service_link.name
            interface_type  = service_link.interface_type
            interface_id    = service_link.interface_id
            subinterface_id = try(service_link.subinterface_id, null)
            ipv4_subnet     = try(service_link.ipv4_subnet, null)
            remote_as       = try(service_link.remote_as, null)
            mtu             = service_link.mtu
            cdp             = service_link.cdp
            lldp            = service_link.lldp
            shutdown        = service_link.shutdown
          }
        ]
      ]
    ]) : link.key => link
    if contains(keys(local.routers_pe_xr), link.router)
  }

}