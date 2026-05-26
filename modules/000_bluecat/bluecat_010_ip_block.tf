resource "bluecat_ipv4block" "p2p_supernet" {
  configuration = local.network_info.view
  name          = local.network_info.ipv4_p2p_block_name
  parent_block  = local.network_info.ipv4parent
  address       = split("/", local.network_info.ipv4_p2p_block)[0]
  cidr          = split("/", local.network_info.ipv4_p2p_block)[1]
  ip_version    = "ipv4"
}

resource "bluecat_ipv6block" "p2p_supernet" {
  configuration = local.network_info.view
  name          = local.network_info.ipv6_p2p_block_name
  parent_block  = local.network_info.ipv6parent
  address       = split("/", local.network_info.ipv6_p2p_block)[0]
  cidr          = split("/", local.network_info.ipv6_p2p_block)[1]
  ip_version    = "ipv6"
}
/*
resource "bluecat_ipv4block" "loopbacks" {
  configuration = local.ipv4block.view
  name          = "loopbacks-${local.ipv4block.ipv4block_name}"
  parent_block  = bluecat_ipv4block.ipv4block.id
  address       = split("/", local.ipv4block.ipv4block_loopbacks)[0]
  cidr          = split("/", local.ipv4block.ipv4block_loopbacks)[1]
  ip_version    = "ipv4"
}
*/