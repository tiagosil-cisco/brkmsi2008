# =============================================================================
# Module: vrfs — BGP VRF Neighbor Address Family
# =============================================================================
# Applies route policies to the IPv4 unicast AF for each CE BGP session.
# Inbound policy = RPL_ALLOW_ALL (accept all CE prefixes).
# Outbound policy = null (no outbound filtering configured yet).
# Only Ethernet links with a defined ipv4_subnet and remote_as are included —
# loopback interfaces and links without a CE AS are excluded.
# depends_on ensures the VRF AF resource is created before neighbor AF.
# =============================================================================

# Per-CE-neighbor AF config — applies inbound route policy
resource "iosxr_router_bgp_vrf_neighbor_address_family" "af_ipv4_unicast" {
  delete_mode = "all"
  depends_on  = [iosxr_router_bgp_vrf_address_family.ipv4_unicast]

  for_each = {
    for key, link in local.service_links_pe_xr_by_key : key => link
    if lower(try(link.interface_type, "")) != "loopback"
    && try(link.ipv4_subnet, null) != null
    && try(link.remote_as, null) != null
  }

  device    = each.value.router
  as_number = local.backbone.general.bgp.as_number
  vrf_name  = each.value.vrf
  address   = cidrhost(each.value.ipv4_subnet, 2)
  af_name   = "ipv4-unicast"

  # Reference route policies if they exist
  route_policy_in  = try(iosxr_route_policy.rpl_allow_all[each.value.router].route_policy_name, null)
  route_policy_out = null
}