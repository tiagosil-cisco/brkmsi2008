resource "iosxr_router_isis_interface" "loopbacks" {
  for_each       = iosxr_interface_loopback.loopback_xr
  device         = each.value.device
  process_id     = iosxr_router_isis.process[each.value.device].process_id
  interface_name = "Loopback${each.value.name}"
}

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