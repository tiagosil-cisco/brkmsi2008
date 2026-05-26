resource "iosxr_segment_routing_v6" "srv6" {
  delete_mode = "attributes"
  for_each    = local.locators_by_device_xr
  device      = each.key

  locators = [
    for locator in each.value : merge(
      {
        locator_enable         = true
        name                   = locator.name
        micro_segment_behavior = locator.micro_segment_behavior
        prefix                 = locator.prefix
        prefix_length          = locator.prefix_length
      },
      locator.algorithm != 0 ? { algorithm = locator.algorithm } : {}
    )
  ]
}