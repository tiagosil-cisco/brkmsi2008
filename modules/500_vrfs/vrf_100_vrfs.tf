resource "iosxr_vrf" "vrfs" {
  delete_mode  = "attributes"
  for_each     = local.service_nodes_pe_xr_by_key
  device       = each.value.router
  vrf_name     = each.value.vrf
  ipv4_unicast = true

  ipv4_unicast_import_route_target_two_byte_as_format = [
    {
      two_byte_as_number = each.value.bgp_as
      asn2_index         = each.value.rt_asn2_index
      stitching          = "disable"
    }
  ]
  ipv4_unicast_export_route_target_two_byte_as_format = [
    {
      two_byte_as_number = each.value.bgp_as
      asn2_index         = each.value.rt_asn2_index
      stitching          = "disable"
    }
  ]
}

resource "iosxe_vrf" "vrfs" {
    for_each     = local.service_nodes_pe_xe_by_key
  device       = each.value.router
  name     = each.value.vrf
  
  rd_auto                  = true
  address_family_ipv4 = true
  ipv4_route_target_import = [
    {
      value = "${each.value.bgp_as}:${each.value.rt_asn2_index}"
    }
  ]
    ipv4_route_target_export = [
        {
        value = "${each.value.bgp_as}:${each.value.rt_asn2_index}"
        }
    ]
}