# =============================================================================
# Module: bgp — Neighbor Groups and Peering
# =============================================================================
# Two neighbor groups are created on XR routers:
#   PE_TO_RR_GROUP — used by PE routers to peer with RRs (next-hop-self set)
#   RR_TO_PE_GROUP — used by RR routers to reflect routes to PEs (RR client)
#
# Both groups use Loopback0 as update-source and carry VPNv4+VPNv6 families.
# IPv6 loopback addresses are used for session transport, which is required
# for SRv6 VPN use cases where the BGP next-hop must be an IPv6 address.
#
# XE PE-to-RR sessions are configured as individual neighbors (the XE provider
# does not support neighbor groups in the same way as XR).
# =============================================================================

# Neighbor group template applied to every XR PE's RR sessions
resource "iosxr_router_bgp_neighbor_group" "pe_to_rr_group" {
  delete_mode   = "attributes"
  for_each      = local.routers_pe_xr
  device        = each.key
  as_number     = local.backbone.general.bgp.as_number
  name          = "PE_TO_RR_GROUP"
  remote_as     = local.backbone.general.bgp.as_number
  update_source = "Loopback0"
  address_family = [
    {
      af_name       = "vpnv4-unicast"
      next_hop_self = true
    },
    {
      af_name       = "vpnv6-unicast"
      next_hop_self = true
    }
  ]
}

# Neighbor group template applied to every XR RR's PE sessions
resource "iosxr_router_bgp_neighbor_group" "rr_to_pe_group" {
  delete_mode   = "attributes"
  for_each      = local.routers_rr_xr
  device        = each.key
  as_number     = local.backbone.general.bgp.as_number
  name          = "RR_TO_PE_GROUP"
  remote_as     = local.backbone.general.bgp.as_number
  update_source = "Loopback0"
  address_family = [
    {
      af_name                = "vpnv4-unicast"
      route_reflector_client = true
    },
    {
      af_name                = "vpnv6-unicast"
      route_reflector_client = true
    }
  ]
}

# XR PE neighbors — each PE gets a neighbor entry pointing at every RR
resource "iosxr_router_bgp" "pe_to_rr" {
  delete_mode = "attributes"
  for_each    = local.routers_pe_xr
  device      = each.key
  as_number   = local.backbone.general.bgp.as_number
  neighbors = [
    for rr_name, rr_data in local.routers_rr_xr : {
      address            = cidrhost(rr_data.general.ipv6_loopback, 0)
      use_neighbor_group = iosxr_router_bgp_neighbor_group.pe_to_rr_group[each.key].name

    }
  ]
}

# XR RR neighbors — each RR gets a neighbor entry pointing at every PE
resource "iosxr_router_bgp" "rr_to_pe" {
  delete_mode = "attributes"
  for_each    = local.routers_rr_xr
  device      = each.key
  as_number   = local.backbone.general.bgp.as_number
  neighbors = [
    for pe_name, pe_data in local.routers_pe_xr : {
      address            = cidrhost(pe_data.general.ipv6_loopback, 0)
      use_neighbor_group = iosxr_router_bgp_neighbor_group.rr_to_pe_group[each.key].name
    }
  ]
}


# XE PE neighbors — cartesian product of XE PEs × XR RRs, keyed as "pe-rr"
resource "iosxe_bgp_neighbor" "pe_to_rr" {
  for_each = {
    for pair in flatten([
      for pe_name, pe_data in local.routers_pe_xe : [
        for rr_name, rr_data in local.routers_rr_xr : {
          key     = "${pe_name}-${rr_name}"
          pe_name = pe_name
          rr_data = rr_data
        }
      ]
    ]) : pair.key => pair
  }

  device                           = each.value.pe_name
  asn                              = local.backbone.general.bgp.as_number
  ip                               = cidrhost(each.value.rr_data.general.ipv6_loopback, 0)
  remote_as                        = local.backbone.general.bgp.as_number
  log_neighbor_changes             = true
  update_source_interface_loopback = 0
}