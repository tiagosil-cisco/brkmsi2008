# =============================================================================
# Module: vrfs — Provider Requirements
# =============================================================================
# Provisions L3VPN VRFs and all associated configuration on PE routers.
# Resources are split into numbered files:
#   100 — VRF creation with import/export route targets
#   200 — CE-facing interfaces (Ethernet and Loopback) placed into VRFs
#   400 — RPL_ALLOW_ALL route policy (prerequisite for BGP VRF neighbors)
#   500 — BGP VRF context (per-VRF BGP with CE neighbor statements)
#   600 — BGP VRF address family (IPv4 unicast + SRv6 locator binding)
#   700 — BGP VRF neighbor address family (inbound/outbound route policies)
# =============================================================================

terraform {
  required_providers {
    iosxr = { source = "CiscoDevNet/iosxr" }
    iosxe = { source = "CiscoDevNet/iosxe" }
  }
}

