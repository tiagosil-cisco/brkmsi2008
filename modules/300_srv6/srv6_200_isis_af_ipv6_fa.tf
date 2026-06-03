# =============================================================================
# Module: srv6 — IS-IS IPv6 AF SRv6 Locator Attachment
# =============================================================================
# Attaches SRv6 locators to the IS-IS IPv6 unicast address family on each XR
# router. This is what makes SRv6 SIDs reachable via IS-IS advertisements.
# Done in the srv6 module (not the isis module) because it depends on the
# locators being defined first, and uses the passed-in process ID variable.
# =============================================================================

# Attach all per-device locators to the IS-IS IPv6 AF at Level 2
resource "iosxr_router_isis_address_family" "isis_af_ipv6_flex_algo" {
  delete_mode = "attributes"
  for_each    = local.backbone_routers_xr
  device      = each.key
  process_id  = var.isis_process_id_by_device[each.key]
  af_name     = "ipv6"
  saf_name    = "unicast"

  segment_routing_srv6_locators = [
    for locator in local.locators_by_device_xr[each.key] : {
      locator_name = locator.name
      level        = 2
    }
  ]
}