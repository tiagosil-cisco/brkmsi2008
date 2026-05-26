resource "iosxr_router_bgp_address_family" "vpnv4_unicast" {
  delete_mode = "attributes"
  for_each    = local.backbone_routers_xr
  device      = each.key
  as_number   = local.backbone.general.bgp.as_number
  af_name     = "vpnv4-unicast"
}

resource "iosxr_router_bgp_address_family" "vpnv6_unicast" {
  delete_mode = "attributes"
  for_each    = local.backbone_routers_xr
  device      = each.key
  as_number   = local.backbone.general.bgp.as_number
  af_name     = "vpnv6-unicast"
}

/*
resource "iosxe_bgp_address_family_vpnv4" "vpnv4_unicast" {
    for_each    = local.backbone_routers_xe
  device      = each.key
  asn     = local.backbone.general.bgp.as_number
  af_name = "unicast"
}

resource "iosxe_bgp_address_family_vpnv6" "vpnv6_unicast" {
    for_each    = local.backbone_routers_xe
  device      = each.key
  asn     = local.backbone.general.bgp.as_number
  af_name = "unicast"
}

*/