# =============================================================================
# Module: isis — Address Families (IOS-XR)
# =============================================================================
# Enables IPv4 and IPv6 unicast AFs under the IS-IS process.
# Both use Loopback0 as router-id. Loopback0 is also the MPLS TE router-id.
# mpls_ldp_auto_config = false — LDP is not used; SR-MPLS handles label distribution.
# microloop_avoidance is active on IPv4; IPv6 support is pending XR validation.
# SRv6 locator attachment to the IPv6 AF is done in srv6_200_isis_af_ipv6_fa.tf.
# =============================================================================

# IPv4 unicast AF — wide metrics + microloop avoidance enabled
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

# IPv6 unicast AF — required for SRv6 reachability; SRv6 locators added by srv6 module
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