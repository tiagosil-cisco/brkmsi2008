# =============================================================================
# Root Module — Module Orchestration
# =============================================================================
# Invokes child modules in strict dependency order:
#   1. bluecat   — IPAM allocation (currently disabled; IPs are pre-allocated)
#   2. p2p_links — Physical interface configuration (IPv4/IPv6 dual-stack)
#   3. isis      — IS-IS routing process, address families, and interfaces
#   4. srv6      — SRv6 locators, flex-algo, PCE/PCC configuration
#   5. bgp       — iBGP process, address families, and PE-to-RR peering
#   6. vrfs      — L3VPN VRFs, CE-facing interfaces, and BGP VRF config
#
# The isis module exports process IDs via output, which the srv6 module
# consumes to attach SRv6 locators to the correct IS-IS instances without
# re-reading backbone.json.
# =============================================================================

# BlueCat IPAM is disabled — IPs are already allocated in the data files.
# Re-enable if IPAM records need to be created/updated.
/*
module "bluecat" {
  source = "./modules/000_bluecat"
}
*/

# Step 1: Configure point-to-point Ethernet interfaces on XR and XE routers
module "p2p_links" {
  //depends_on = [module.bluecat]
  source = "./modules/100_p2p_links"
}

# Step 2: Enable IS-IS process, address families, loopbacks, and per-interface settings
module "isis" {
  depends_on = [module.p2p_links]
  source     = "./modules/200_isis"
}

# Step 3: Configure SRv6 locators, IS-IS flex-algo, and PCEP (PCE + PCC)
# isis_process_id_by_device is passed to avoid re-reading backbone.json
module "srv6" {
  depends_on                = [module.isis]
  source                    = "./modules/300_srv6"
  isis_process_id_by_device = module.isis.iosxr_isis_process_id_by_device
}

# Step 4: Configure iBGP process, global address families, and neighbor groups
module "bgp" {
  depends_on = [module.srv6]
  source     = "./modules/400_bgp"
}

# Step 5: Create L3VPN VRFs, CE-facing interfaces, route policies, and BGP VRF peering
module "vrfs" {
  depends_on = [module.bgp]
  source     = "./modules/500_vrfs"
}
