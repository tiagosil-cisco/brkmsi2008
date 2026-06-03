# =============================================================================
# Module: bgp — Global Address Families
# =============================================================================
# Enables VPNv4 and VPNv6 unicast address families on all XR backbone routers.
# These global AFs are required before per-VRF BGP AFs can be configured.
# XE VPNv4/v6 AFs are commented out — the XE provider resource schema for
# these families is not yet in use in this lab.
# =============================================================================

# VPNv4 unicast global AF — required for IPv4 L3VPN service delivery
resource "iosxr_router_bgp_address_family" "vpnv4_unicast" {
  delete_mode = "attributes"
  for_each    = local.backbone_routers_xr
  device      = each.key
  as_number   = local.backbone.general.bgp.as_number
  af_name     = "vpnv4-unicast"
}

# VPNv6 unicast global AF — required for IPv6 L3VPN / SRv6 VPN delivery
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