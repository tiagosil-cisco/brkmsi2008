
# =============================================================================
# Module: vrfs — CE-Facing Interfaces
# =============================================================================
# Creates Ethernet and Loopback interfaces inside each VRF on XR PE routers.
# Links come from service_links_pe_xr_by_key; interface_type determines which
# resource is used. Loopbacks use host index 0 (the prefix address itself)
# while Ethernet links use host index 1 (PE side of the /30).
# The CE neighbor is assumed to use host index 2 (configured in vrf_500).
# =============================================================================

# CE-facing Ethernet interfaces placed inside the VRF
resource "iosxr_interface_ethernet" "links" {
  delete_mode = "attributes"
  for_each = {
    for key, link in local.service_links_pe_xr_by_key : key => link
    if lower(try(link.interface_type, "")) != "loopback"
  }
  device       = each.value.router
  vrf          = each.value.vrf
  type         = each.value.interface_type
  name         = each.value.interface_id
  description  = "p2p-${replace(each.key, "/", "-")}"
  shutdown     = try(tobool(each.value.shutdown), false)
  mtu          = each.value.mtu
  cdp          = each.value.cdp
  lldp         = each.value.lldp
  ipv4_address = cidrhost(each.value.ipv4_subnet, 1)
  ipv4_netmask = cidrnetmask(each.value.ipv4_subnet)

}


# CE-facing Loopback interfaces placed inside the VRF
resource "iosxr_interface_loopback" "links" {
  delete_mode = "attributes"
  for_each = {
    for key, link in local.service_links_pe_xr_by_key : key => link
    if lower(try(link.interface_type, "")) == "loopback"
  }
  device       = each.value.router
  vrf          = each.value.vrf
  name         = each.value.interface_id
  description  = "p2p-${replace(each.key, "/", "-")}"
  shutdown     = try(tobool(each.value.shutdown), false)
  ipv4_address = cidrhost(each.value.ipv4_subnet, 0)
  ipv4_netmask = cidrnetmask(each.value.ipv4_subnet)

}