resource "iosxr_router_isis_address_family" "ipv4_unicast" {
  for_each                                  = local.backbone_routers_xr
  device                                    = each.key
  process_id                                = iosxr_router_isis.process[each.key].process_id
  af_name                                   = "ipv4"
  saf_name                                  = "unicast"
  router_id_interface_name                  = "Loopback0"
  mpls_traffic_eng_router_id_interface_name = "Loopback0"
  mpls_ldp_auto_config                      = false
  metric_style_wide_transition              = true
  metric_style_levels = [
    {
      level_number    = 2
      wide_transition = true
    }
  ]
  microloop_avoidance = true

}

resource "iosxr_router_isis_address_family" "ipv6_unicast" {
  for_each                 = local.backbone_routers_xr
  device                   = each.key
  process_id               = iosxr_router_isis.process[each.key].process_id
  af_name                  = "ipv6"
  saf_name                 = "unicast"
  router_id_interface_name = "Loopback0"

  metric_style_levels = [
    {
      level_number    = 2
      wide_transition = true
    }
  ]
  //microloop_avoidance = true

}