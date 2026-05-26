locals {
  routers = jsondecode(file("${path.module}/data/routers.json"))

  routers_xr = [
    for router in local.routers : router
    if lower(try(router.ios_type, "")) == "iosxr"
  ]

  routers_xe = [
    for router in local.routers : router
    if lower(try(router.ios_type, "")) == "iosxe"
  ]
}