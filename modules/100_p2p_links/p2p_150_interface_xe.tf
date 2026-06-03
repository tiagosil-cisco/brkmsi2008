# =============================================================================
# Module: p2p_links — IOS-XE Ethernet Interfaces
# =============================================================================
# Mirror of p2p_100_interface_xr.tf for IOS-XE devices.
# XE uses ipv4_address_mask (dotted-decimal) instead of ipv4_netmask, and
# IPv6 addresses are expressed as a combined prefix string rather than
# separate address + prefix_length fields.
# =============================================================================

# Side-A XE interfaces — iterated over links where side_a is an XE device
resource "iosxe_interface_ethernet" "int_xe_side_a" {
  for_each = {
    for link_id, link in local.backbone_links : link_id => link
    if lookup(local.router_ios_type_by_name, link.side_a, "") == "iosxe"
  }
  device            = each.value.side_a
  type              = replace(each.value.side_a_interface, "/[0-9].*$/", "")
  name              = replace(each.value.side_a_interface, "/^[^0-9]+/", "")
  shutdown          = false
  mtu               = each.value.mtu_a
  bandwidth         = each.value.bandwidth
  description       = "${each.value.side_a}-${each.value.side_a_interface}-${each.value.side_b}-${each.value.side_b_interface}"
  load_interval     = 30
  ipv4_address      = cidrhost(each.value.ipv4_p2p, 1)
  ipv4_address_mask = cidrnetmask(each.value.ipv4_p2p)
  ipv6_enable       = true
  ipv6_addresses = [
    {
      prefix = "${cidrhost(each.value.ipv6_p2p, 0)}/${tonumber(split("/", each.value.ipv6_p2p)[1])}"

    }
  ]
}

# Side-B XE interfaces — iterated over links where side_b is an XE device
resource "iosxe_interface_ethernet" "int_xe_side_b" {
  for_each = {
    for link_id, link in local.backbone_links : link_id => link
    if lookup(local.router_ios_type_by_name, link.side_b, "") == "iosxe"
  }
  device            = each.value.side_b
  type              = replace(each.value.side_b_interface, "/[0-9].*$/", "")
  name              = replace(each.value.side_b_interface, "/^[^0-9]+/", "")
  shutdown          = false
  mtu               = each.value.mtu_b
  bandwidth         = each.value.bandwidth
  description       = "${each.value.side_a}-${each.value.side_a_interface}-${each.value.side_b}-${each.value.side_b_interface}"
  load_interval     = 30
  ipv4_address      = cidrhost(each.value.ipv4_p2p, 2)
  ipv4_address_mask = cidrnetmask(each.value.ipv4_p2p)
  ipv6_enable       = true
  ipv6_addresses = [
    {
      prefix = "${cidrhost(each.value.ipv6_p2p, 1)}/${tonumber(split("/", each.value.ipv6_p2p)[1])}"

    }
  ]
}