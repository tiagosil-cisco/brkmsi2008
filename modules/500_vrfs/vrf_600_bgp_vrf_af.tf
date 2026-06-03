# =============================================================================
# Module: vrfs — BGP VRF Address Family
# =============================================================================
# Enables IPv4 unicast AF in each BGP VRF context and binds the SRv6 locator
# for this VRF (from l3vpn_services.json srv6_locator field).
# per_vrf allocation mode means one End.DT4 SID per VRF rather than per-prefix,
# which is the standard uSID mode for L3VPN over SRv6.
# Iterated from iosxr_router_bgp_vrf.bgp_vrf to stay aligned with VRFs that
# were actually created (not all service_nodes entries have BGP VRF context).
# =============================================================================

# IPv4 unicast AF per BGP VRF — binds SRv6 locator and enables redistribution
resource "iosxr_router_bgp_vrf_address_family" "ipv4_unicast" {
  delete_mode = "all"

  # Keep AF instances aligned with the BGP VRF resources that are actually created.
  for_each = iosxr_router_bgp_vrf.bgp_vrf

  device   = each.value.device
  as_number = each.value.as_number
  vrf_name = each.value.vrf_name
  af_name  = "ipv4-unicast"

  segment_routing_srv6_locator            = try(local.service_nodes_pe_xr_by_key[each.key].srv6_locator, null)
  segment_routing_srv6_alloc_mode_per_vrf = true
  redistribute_connected                  = try(local.service_nodes_pe_xr_by_key[each.key].redistribute_connected, null)
}
