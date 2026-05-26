resource "iosxr_router_isis_interface_address_family" "p2p_links_side_a_ipv4" {
  for_each = {
    for link_id, link in local.backbone_links : link_id => link
    if lookup(local.router_ios_type_by_name, link.side_a, "") == "iosxr"
  }
  device         = each.value.side_a
  process_id     = iosxr_router_isis.process[each.value.side_a].process_id
  interface_name = each.value.side_a_interface
  af_name        = "ipv4"
  saf_name       = "unicast"
  metric_default = 200
}

resource "iosxr_router_isis_interface_address_family" "p2p_links_side_b_ipv4" {
  for_each = {
    for link_id, link in local.backbone_links : link_id => link
    if lookup(local.router_ios_type_by_name, link.side_b, "") == "iosxr"
  }
  device         = each.value.side_b
  process_id     = iosxr_router_isis.process[each.value.side_b].process_id
  interface_name = each.value.side_b_interface
  af_name        = "ipv4"
  saf_name       = "unicast"
  metric_default = 200


}

resource "iosxr_router_isis_interface_address_family" "p2p_links_side_a_ipv6" {
  for_each = {
    for link_id, link in local.backbone_links : link_id => link
    if lookup(local.router_ios_type_by_name, link.side_a, "") == "iosxr"
  }
  device         = each.value.side_a
  process_id     = iosxr_router_isis.process[each.value.side_a].process_id
  interface_name = each.value.side_a_interface
  af_name        = "ipv6"
  saf_name       = "unicast"
  metric_default = 400
}

resource "iosxr_router_isis_interface_address_family" "p2p_links_side_b_ipv6" {
  for_each = {
    for link_id, link in local.backbone_links : link_id => link
    if lookup(local.router_ios_type_by_name, link.side_b, "") == "iosxr"
  }
  device         = each.value.side_b
  process_id     = iosxr_router_isis.process[each.value.side_b].process_id
  interface_name = each.value.side_b_interface
  af_name        = "ipv6"
  saf_name       = "unicast"
  metric_default = 400


}

resource "iosxr_router_isis_interface_address_family" "loopbacks_ipv4" {
  for_each       = iosxr_interface_loopback.loopback_xr
  device         = each.value.device
  process_id     = iosxr_router_isis.process[each.value.device].process_id
  interface_name = "Loopback${each.value.name}"
  af_name        = "ipv4"
  saf_name       = "unicast"
  metric_default = 200
}

resource "iosxr_router_isis_interface_address_family" "loopbacks_ipv6" {
  for_each       = iosxr_interface_loopback.loopback_xr
  device         = each.value.device
  process_id     = iosxr_router_isis.process[each.value.device].process_id
  interface_name = "Loopback${each.value.name}"
  af_name        = "ipv6"
  saf_name       = "unicast"
  metric_default = 200
}