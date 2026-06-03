# =============================================================================
# Module: isis — IS-IS Loopback Interface Enrollment
# =============================================================================
# Enrolls Loopback0 in IS-IS on all backbone routers.
# XR loopbacks reference the loopback resource created in isis_050_loopbacks.tf
# to ensure the interface exists before the ISIS config is applied.
# XE uses iosxe_interface_isis with an explicit Level-2 metric of 200.
# =============================================================================

# XR loopbacks — iterated from the loopback resource to guarantee ordering
resource "iosxr_router_isis_interface" "loopbacks" {
  for_each       = iosxr_interface_loopback.loopback_xr
  device         = each.value.device
  process_id     = iosxr_router_isis.process[each.value.device].process_id
  interface_name = "Loopback${each.value.name}"
}

# XE loopbacks — the XE provider uses iosxe_interface_isis for IS-IS enrollment
resource "iosxe_interface_isis" "loopbacks" {
  for_each = iosxe_interface_loopback.loopback_xe
  device   = each.value.device
  type     = "Loopback"
  name     = each.value.name
  ipv4_metric_levels = [
    {
      level = "level-2"
      value = 200
    }
  ]
}