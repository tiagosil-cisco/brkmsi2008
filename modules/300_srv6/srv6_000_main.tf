# =============================================================================
# Module: srv6 — Provider Requirements
# =============================================================================
# Configures Segment Routing v6 on the backbone. Resources are split into:
#   100 — SRv6 locators (XR only; per-device, per-locator)
#   200 — IS-IS IPv6 AF with SRv6 locator attachment (required for SRv6 reachability)
#   300 — IS-IS flex-algo definitions (TE, delay, latency algorithms)
#   400 — PCE (Path Computation Element) process configuration
#   450 — PCC (Path Computation Client) on PE routers pointing at PCE
# =============================================================================

terraform {
  required_providers {
    iosxr = { source = "CiscoDevNet/iosxr" }
    iosxe = { source = "CiscoDevNet/iosxe" }
  }
}

