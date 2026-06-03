# =============================================================================
# Module: srv6 — Path Computation Element (PCE)
# =============================================================================
# Enables the PCE process on designated PCE routers (role=pce in backbone.json).
# PCE uses the IPv6 loopback address for PCEP sessions with PE clients.
# The encrypted password is a shared PCEP authentication key.
# delete_mode = "all" tears down the entire PCE process on destroy.
# =============================================================================

# PCE process — one per router with role=pce
resource "iosxr_pce" "pce" {
  delete_mode = "all"
  for_each    = local.routers_pce
  device      = each.key


  address_ipv6       = cidrhost(each.value.general.ipv6_loopback, 0)
  password_encrypted = "04784A150C2E1D1C5A"


}
