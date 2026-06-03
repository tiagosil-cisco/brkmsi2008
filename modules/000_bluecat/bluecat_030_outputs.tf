
# Outputs are disabled — uncomment if consuming modules need IPAM subnet details.
/*
output "p2p_links" {
  description = "P2P link allocations derived from backbone_links.json with IPv4/IPv6 subnets and endpoint addresses"
  value       = local.p2p_links
}

output "p2p_links_ipv4" {
  description = "P2P link IPv4 allocations"
  value = {
    for link_id, link in local.p2p_links : link_id => {
      subnet        = link.ipv4_subnet
      side_a        = link.side_a
      side_b        = link.side_b
      side_a_ip     = link.ipv4_side_a
      side_b_ip     = link.ipv4_side_b
      prefix_length = link.ipv4_prefix_length
    }
  }
}

output "p2p_links_ipv6" {
  description = "P2P link IPv6 allocations"
  value = {
    for link_id, link in local.p2p_links : link_id => {
      subnet        = link.ipv6_subnet
      side_a        = link.side_a
      side_b        = link.side_b
      side_a_ip     = link.ipv6_side_a
      side_b_ip     = link.ipv6_side_b
      prefix_length = link.ipv6_prefix_length
    }
  }
}
*/