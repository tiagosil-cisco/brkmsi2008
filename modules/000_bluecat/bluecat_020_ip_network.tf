
# =============================================================================
# Module: bluecat — Per-Link IP Networks
# =============================================================================
# Creates one IPv4 /30 and one IPv6 /127 BlueCat network per backbone link.
# Networks are named "p2p-<link-id>" and nested under the supernet blocks.
# =============================================================================

# One /30 IPv4 network per backbone link
resource "bluecat_ipv4network" "p2p_links" {
  for_each = local.backbone_links

  configuration = local.network_info.view
  name          = "p2p-${replace(each.key, "/", "-")}"
  parent_block  = bluecat_ipv4block.p2p_supernet.id
  size          = 4
  ip_version    = "ipv4"
}


# One /127 IPv6 network per backbone link
resource "bluecat_ipv6network" "p2p_links" {
  for_each = local.backbone_links

  configuration = local.network_info.view
  name          = "p2p-${replace(each.key, "/", "-")}"
  parent_block  = bluecat_ipv6block.p2p_supernet.id
  size          = 127
  ip_version    = "ipv6"
}
