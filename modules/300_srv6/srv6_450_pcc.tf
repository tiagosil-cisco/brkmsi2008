# =============================================================================
# Module: srv6 — Path Computation Client (PCC) on PE Routers
# =============================================================================
# Configures each XR PE router to connect to all PCE routers discovered in
# iosxr_pce.pce. The PCE IPv6 addresses are referenced directly from the PCE
# resource to guarantee creation order without explicit depends_on.
# =============================================================================

# PCC config on every XR PE — dynamically points at all configured PCEs
resource "iosxr_segment_routing_te" "pcc" {

  delete_mode = "attributes"
  for_each    = local.routers_pe_xr
  device      = each.key

  pce_peers_ipv6 = [
    for pce in iosxr_pce.pce : {
      pce_address        = pce.address_ipv6
      password_encrypted = "04784A150C2E1D1C5A"
    }
  ]
}