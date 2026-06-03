# =============================================================================
# Module: isis — Provider Requirements
# =============================================================================
# IS-IS configuration spans both IOS-XR and IOS-XE routers in the backbone,
# so both providers are declared. Resources are split into numbered files:
#   050 — Loopback interfaces
#   100 — IS-IS process
#   200 — Address families
#   300/350 — Interface enrollment (P2P + loopbacks)
#   400 — Per-interface address-family metrics
#   900 — Outputs consumed by the srv6 module
# =============================================================================

terraform {
  required_providers {
    iosxr = { source = "CiscoDevNet/iosxr" }
    iosxe = { source = "CiscoDevNet/iosxe" }
  }
}

