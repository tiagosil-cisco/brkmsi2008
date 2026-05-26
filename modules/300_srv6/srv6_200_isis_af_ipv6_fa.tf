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