
resource "bluecat_ipv4network" "p2p_links" {
  for_each = local.backbone_links

  configuration = local.network_info.view
  name          = "p2p-${replace(each.key, "/", "-")}"
  parent_block  = bluecat_ipv4block.p2p_supernet.id
  size          = 4
  ip_version    = "ipv4"
}


resource "bluecat_ipv6network" "p2p_links" {
  for_each = local.backbone_links

  configuration = local.network_info.view
  name          = "p2p-${replace(each.key, "/", "-")}"
  parent_block  = bluecat_ipv6block.p2p_supernet.id
  size          = 127
  ip_version    = "ipv6"
}
