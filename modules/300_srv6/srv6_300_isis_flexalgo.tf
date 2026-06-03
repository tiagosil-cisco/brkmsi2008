# =============================================================================
# Module: srv6 — IS-IS Flex-Algo Definitions
# =============================================================================
# Adds flex-algo definitions to the IS-IS process on all XR backbone routers.
# Flex-algos are defined globally in backbone.json (general.flex_algos) and
# applied identically on every router in the backbone.
# affinity_exclude_any is conditionally set — an empty string means no
# affinity constraint, so null is passed to suppress the attribute.
# This resource modifies the existing IS-IS process (delete_mode=attributes)
# rather than recreating it.
# =============================================================================

# Applies flex-algo definitions (TE=133, delay=134, etc.) to the IS-IS process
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