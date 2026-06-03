# =============================================================================
# Module: p2p_links — IOS-XR Ethernet Interfaces
# =============================================================================
# Creates one interface resource per backbone link endpoint where the router
# is IOS-XR. Side A gets host index .1, side B gets .2 from the /30 IPv4
# prefix; IPv6 uses index 0 and 1 from the /127.
# delete_mode = "attributes" removes only the managed attributes on destroy,
# leaving the physical interface intact.
# =============================================================================

# Side-A XR interfaces — iterated over links where side_a is an XR device
resource "iosxr_interface_ethernet" "int_xr_side_a" {
  delete_mode = "attributes"
  for_each = {
    for link_id, link in local.backbone_links : link_id => link
    if lookup(local.router_ios_type_by_name, link.side_a, "") == "iosxr"
  }
  device   = each.value.side_a
  type     = replace(each.value.side_a_interface, "/[0-9].*$/", "")
  name     = replace(each.value.side_a_interface, "/^[^0-9]+/", "")
  shutdown = false

  mtu           = each.value.mtu_a
  bandwidth     = each.value.bandwidth
  description   = "${each.value.side_a}-${each.value.side_a_interface}-${each.value.side_b}-${each.value.side_b_interface}"
  load_interval = 30
  ipv4_address  = cidrhost(each.value.ipv4_p2p, 1)
  ipv4_netmask  = cidrnetmask(each.value.ipv4_p2p)
  ipv6_enable   = true
  ipv6_addresses = [
    {
      address       = cidrhost(each.value.ipv6_p2p, 0)
      prefix_length = tonumber(split("/", each.value.ipv6_p2p)[1])

    }
  ]
}

# Side-B XR interfaces — iterated over links where side_b is an XR device
resource "iosxr_interface_ethernet" "int_xr_side_b" {
  delete_mode = "attributes"
  for_each = {
    for link_id, link in local.backbone_links : link_id => link
    if lookup(local.router_ios_type_by_name, link.side_b, "") == "iosxr"
  }
  device        = each.value.side_b
  type          = replace(each.value.side_b_interface, "/[0-9].*$/", "")
  name          = replace(each.value.side_b_interface, "/^[^0-9]+/", "")
  shutdown      = false
  mtu           = each.value.mtu_b
  bandwidth     = each.value.bandwidth
  description   = "${each.value.side_a}-${each.value.side_a_interface}-${each.value.side_b}-${each.value.side_b_interface}"
  load_interval = 30
  ipv4_address  = cidrhost(each.value.ipv4_p2p, 2)
  ipv4_netmask  = cidrnetmask(each.value.ipv4_p2p)
  ipv6_enable   = true
  ipv6_addresses = [
    {
      address       = cidrhost(each.value.ipv6_p2p, 1)
      prefix_length = tonumber(split("/", each.value.ipv6_p2p)[1])

    }
  ]
}