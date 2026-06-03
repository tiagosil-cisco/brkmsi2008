# =============================================================================
# Module: isis — Loopback Interfaces
# =============================================================================
# Creates Loopback0 on every backbone router with dual-stack addresses from
# backbone.json (general.ipv4_loopback / general.ipv6_loopback per router).
# Loopback0 is the IS-IS router-id and the BGP update-source for all sessions.
# delete_mode = "all" removes the entire loopback on destroy.
# =============================================================================

# IOS-XR Loopback0 — XR uses separate address + prefix_length fields for IPv6
resource "iosxr_interface_loopback" "loopback_xr" {
  delete_mode  = "all"
  for_each     = local.backbone_routers_xr
  device       = each.key
  name         = "0"
  shutdown     = false
  ipv4_address = cidrhost(each.value.general.ipv4_loopback, 0)
  ipv4_netmask = cidrnetmask(each.value.general.ipv4_loopback)
  ipv6_enable  = true
  ipv6_addresses = [
    {
      address       = cidrhost(each.value.general.ipv6_loopback, 0)
      prefix_length = tonumber(split("/", each.value.general.ipv6_loopback)[1])
    }
  ]
}

# IOS-XE Loopback0 — XE uses a combined IPv6 prefix string
resource "iosxe_interface_loopback" "loopback_xe" {
  delete_mode       = "all"
  for_each          = local.backbone_routers_xe
  device            = each.key
  name              = "0"
  shutdown          = false
  ipv4_address      = cidrhost(each.value.general.ipv4_loopback, 0)
  ipv4_address_mask = cidrnetmask(each.value.general.ipv4_loopback)
  ipv6_enable       = true
  ipv6_addresses = [
    {
      prefix = each.value.general.ipv6_loopback
    }
  ]
}
