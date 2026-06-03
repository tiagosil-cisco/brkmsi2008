# =============================================================================
# Root Module — Local Variables
# =============================================================================
# Reads routers.json and partitions the device list into XR and XE sublists.
# These locals are consumed by the provider blocks in 000_main.tf so each
# provider only targets the devices it knows how to manage.
# =============================================================================

locals {
  # Full device inventory loaded from the JSON data file
  routers = jsondecode(file("${path.module}/data/routers.json"))

  # IOS-XR devices — passed to the iosxr provider
  routers_xr = [
    for router in local.routers : router
    if lower(try(router.ios_type, "")) == "iosxr"
  ]

  # IOS-XE devices — passed to the iosxe provider
  routers_xe = [
    for router in local.routers : router
    if lower(try(router.ios_type, "")) == "iosxe"
  ]
}
