# =============================================================================
# Module: vrfs — Route Policy
# =============================================================================
# Creates a pass-all route policy on every XR PE router. This policy is used
# as the inbound route policy for CE BGP neighbors so all CE-advertised
# prefixes are accepted without filtering.
# Applied before bgp_vrf_neighbor resources to satisfy the depends_on in
# vrf_500_bgp_vrf.tf.
# =============================================================================

# RPL_ALLOW_ALL — permits all prefixes, applied inbound on CE BGP sessions
resource "iosxr_route_policy" "rpl_allow_all" {
  for_each          = local.routers_pe_xr
  device            = each.key
  route_policy_name = "RPL_ALLOW_ALL"
  rpl               = "route-policy RPL_ALLOW_ALL\n  pass\nend-policy\n"
}