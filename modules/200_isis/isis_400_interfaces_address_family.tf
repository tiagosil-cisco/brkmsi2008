# =============================================================================
# Module: isis — Interface Address-Family Metrics (IOS-XR)
# =============================================================================
# Sets per-interface IS-IS metrics for P2P links and loopbacks.
# IPv4 metric = 200 (P2P and loopbacks) to keep traffic on SR-MPLS paths.
# IPv6 metric = 400 (P2P) to prefer IPv4 for SR-MPLS while still advertising
# SRv6 reachability; loopbacks use 200 for IPv6 as well.
# =============================================================================

# Side-A P2P IPv4 metric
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

# Side-B P2P IPv4 metric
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

# Side-A P2P IPv6 metric (higher to prefer SR-MPLS path for IPv4 traffic)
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

# Side-B P2P IPv6 metric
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

# Loopback0 IPv4 metric — same value as P2P to keep cost symmetric
resource "iosxr_router_isis_interface_address_family" "loopbacks_ipv4" {
  for_each       = iosxr_interface_loopback.loopback_xr
  device         = each.value.device
  process_id     = iosxr_router_isis.process[each.value.device].process_id
  interface_name = "Loopback${each.value.name}"
  af_name        = "ipv4"
  saf_name       = "unicast"
  metric_default = 200
}

# Loopback0 IPv6 metric — lower than P2P IPv6 to keep loopback reachability preferred
resource "iosxr_router_isis_interface_address_family" "loopbacks_ipv6" {
  for_each       = iosxr_interface_loopback.loopback_xr
  device         = each.value.device
  process_id     = iosxr_router_isis.process[each.value.device].process_id
  interface_name = "Loopback${each.value.name}"
  af_name        = "ipv6"
  saf_name       = "unicast"
  metric_default = 200
}