# =============================================================================
# Module: bluecat — Local Variables
# =============================================================================
# Loads general network settings and the backbone link inventory.
# network_info drives BlueCat configuration (view, parent blocks, CIDRs).
# p2p_link_ids gives a deterministic sorted list of link keys for iteration.
# =============================================================================

locals {
  general        = jsondecode(file("${path.module}/../../data/general.json"))
  backbone_links = jsondecode(file("${path.module}/../../data/backbone_links.json"))

  # Shortcut alias used in resource arguments throughout this module
  network_info = local.general.network_info
  # Sorted keys guarantee stable for_each ordering across plan/apply runs
  p2p_link_ids = sort(keys(local.backbone_links))

}