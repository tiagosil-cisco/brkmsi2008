# =============================================================================
# Module: bgp — Provider Requirements
# =============================================================================
# Configures iBGP across the backbone for L3VPN service delivery.
# Resources are split into numbered files:
#   100 — BGP process (ASN + router-id) on XR and XE devices
#   200 — Global address families (VPNv4 and VPNv6 unicast)
#   350 — Neighbor groups and PE-to-RR / RR-to-PE neighbor statements
# =============================================================================

terraform {
  required_providers {
    iosxr = { source = "CiscoDevNet/iosxr" }
    iosxe = { source = "CiscoDevNet/iosxe" }
  }
}

