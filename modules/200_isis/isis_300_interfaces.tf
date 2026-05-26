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

