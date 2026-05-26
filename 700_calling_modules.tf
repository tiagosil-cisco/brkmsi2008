/*
module "bluecat" {
  source = "./modules/000_bluecat"
}
*/

module "p2p_links" {
  //depends_on = [module.bluecat]
  source = "./modules/100_p2p_links"
}

module "isis" {
  depends_on = [module.p2p_links]
  source     = "./modules/200_isis"
}

module "srv6" {
  depends_on                = [module.isis]
  source                    = "./modules/300_srv6"
  isis_process_id_by_device = module.isis.iosxr_isis_process_id_by_device
}

module "bgp" {
  depends_on = [module.srv6]
  source     = "./modules/400_bgp"
}

module "vrfs" {
  depends_on = [module.bgp]
  source     = "./modules/500_vrfs"
}