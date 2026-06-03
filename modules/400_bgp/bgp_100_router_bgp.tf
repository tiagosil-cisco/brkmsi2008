# =============================================================================
# Module: bgp — BGP Process
# =============================================================================
# Creates the BGP process on every backbone router. The ASN is shared across
# all routers (single iBGP AS). Router-ID is sourced from the Loopback0
# IPv4 address defined in backbone.json to stay consistent with IS-IS router-id.
# =============================================================================

# IOS-XR BGP process — one instance per XR backbone router
resource "iosxr_router_bgp" "bgp" {

  delete_mode = "attributes"
  for_each    = local.backbone_routers_xr
  device      = each.key
  as_number   = local.backbone.general.bgp.as_number
  bgp_router_id = cidrhost(each.value.general.ipv4_loopback, 0)
}


# IOS-XE BGP process
resource "iosxe_bgp" "bgp" {
  for_each = local.backbone_routers_xe
  device   = each.key
  asn      = local.backbone.general.bgp.as_number
router_id_ip  = cidrhost(each.value.general.ipv4_loopback, 0)
}