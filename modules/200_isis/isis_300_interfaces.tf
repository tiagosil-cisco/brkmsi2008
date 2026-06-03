# =============================================================================
# Module: isis — IS-IS Interface Enrollment for P2P Links (IOS-XR)
# =============================================================================
# Enrolls each backbone P2P link endpoint in the IS-IS process.
# point_to_point = true disables DIS election on known /30 and /127 links.
# Loopback enrollment is in isis_350_int_loopbacks.tf.
# Address-family metrics are set in isis_400_interfaces_address_family.tf.
# =============================================================================

# Side-A XR P2P interfaces enrolled in IS-IS
resource "iosxr_router_isis_interface" "p2p_links_side_a" {
  for_each = {
    for link_id, link in local.backbone_links : link_id => link
    if lookup(local.router_ios_type_by_name, link.side_a, "") == "iosxr"
  }
  device         = each.value.side_a
  process_id     = iosxr_router_isis.process[each.value.side_a].process_id
  interface_name = each.value.side_a_interface
  point_to_point = true
}

# Side-B XR P2P interfaces enrolled in IS-IS
resource "iosxr_router_isis_interface" "p2p_links_side_b" {
  for_each = {
    for link_id, link in local.backbone_links : link_id => link
    if lookup(local.router_ios_type_by_name, link.side_b, "") == "iosxr"
  }
  device         = each.value.side_b
  process_id     = iosxr_router_isis.process[each.value.side_b].process_id
  interface_name = each.value.side_b_interface
  point_to_point = true
}

