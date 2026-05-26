locals {
  general        = jsondecode(file("${path.module}/../../data/general.json"))
  backbone_links = jsondecode(file("${path.module}/../../data/backbone_links.json"))

  network_info = local.general.network_info
  p2p_link_ids = sort(keys(local.backbone_links))

}