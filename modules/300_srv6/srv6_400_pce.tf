resource "iosxr_pce" "pce" {
  delete_mode = "all"
  for_each    = local.routers_pce
  device      = each.key


  address_ipv6       = cidrhost(each.value.general.ipv6_loopback, 0)
  password_encrypted = "04784A150C2E1D1C5A"


}
