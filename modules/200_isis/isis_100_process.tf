
resource "iosxr_router_isis" "process" {
  delete_mode = "all"
  for_each    = local.backbone_routers_xr
  device      = each.key

  process_id = local.backbone.general.isis.isis_process_id
  is_type    = "level-2-only"
  nets = [
    {
      net_id = each.value.isis.net
    }
  ]
  affinity_maps = [
    for affinity in try(local.backbone.general.isis.affinity_maps, []) : {
      affinity_name = affinity.affinity_name
      bit_position  = affinity.bit_position
    }
  ]

}


resource "iosxe_isis" "process" {
  for_each = local.backbone_routers_xe
  device   = each.key
  area_tag = local.backbone.general.isis.isis_process_id
  nets = [
    {
      tag = each.value.isis.net
    }
  ]
  metric_style_wide = true

}