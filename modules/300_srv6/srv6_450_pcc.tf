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