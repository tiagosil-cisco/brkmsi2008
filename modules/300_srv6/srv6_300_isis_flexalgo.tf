resource "iosxr_router_isis" "isis_flex_algo" {
  delete_mode = "attributes"
  for_each    = local.backbone_routers_xr
  device      = each.key
  process_id  = var.isis_process_id_by_device[each.key]
  flex_algos = [
    for algo in local.backbone.general.flex_algos : merge(algo, {
      affinity_exclude_any = trimspace(tostring(try(algo.affinity_exclude_any, ""))) != "" ? [tostring(algo.affinity_exclude_any)] : null
    })
  ]

}