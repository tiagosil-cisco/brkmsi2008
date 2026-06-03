# =============================================================================
# Module: srv6 — SRv6 Locators (IOS-XR)
# =============================================================================
# Configures SRv6 locators on each XR backbone router.
# Each locator is defined in backbone.json under router.<name>.srv6.locators.
# Locators with algorithm != 0 are flex-algo locators (e.g. algo 133=TE,
# 134=delay); the algorithm field is conditionally merged so default-algo
# locators don't set an unnecessary attribute.
# micro_segment_behavior enables uSID (micro-segment) mode for compact SIDs.
# =============================================================================

# One resource instance per device; locators list is built from the local map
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