# =============================================================================
# Module: vrfs — BGP VRF Context
# =============================================================================
# Creates the BGP VRF context and CE neighbor statements on XR PE routers.
# Only created for (VRF, PE) pairs that have at least one Ethernet link with
# both an IPv4 subnet and a remote_as defined — loopback-only VRFs and VRFs
# without CE neighbors are skipped.
# Neighbor addresses use host index 2 of the CE link subnet (CE-side address).
# =============================================================================

# BGP VRF with CE neighbors — only instantiated where CE BGP sessions exist
resource "iosxr_router_bgp_vrf" "bgp_vrf" {
  depends_on  = [iosxr_route_policy.rpl_allow_all]
  delete_mode = "attributes"

  for_each = {
    for key, node in local.service_nodes_pe_xr_by_key : key => node
    if length([
      for link_key, link in local.service_links_pe_xr_by_key : link_key
      if link.router == node.router
      && link.vrf == node.vrf
      && lower(try(link.interface_type, "")) != "loopback"
      && try(link.ipv4_subnet, null) != null
      && try(link.remote_as, null) != null
    ]) > 0
  }

  device    = each.value.router
  as_number = each.value.bgp_as
  vrf_name  = each.value.vrf
  rd_auto   = true

  neighbors = [
    for link_key, link in local.service_links_pe_xr_by_key : {
      address   = cidrhost(link.ipv4_subnet, 2)
      remote_as = tostring(link.remote_as)
    }
    if link.router == each.value.router
    && link.vrf == each.value.vrf
    && lower(try(link.interface_type, "")) != "loopback"
    && try(link.ipv4_subnet, null) != null
    && try(link.remote_as, null) != null
  ]
}
