resource "iosxr_router_bgp" "bgp" {

  delete_mode = "attributes"
  for_each    = local.backbone_routers_xr
  device      = each.key
  as_number   = local.backbone.general.bgp.as_number
}


resource "iosxe_bgp" "bgp" {
  for_each = local.backbone_routers_xe
  device   = each.key
  asn      = local.backbone.general.bgp.as_number

}