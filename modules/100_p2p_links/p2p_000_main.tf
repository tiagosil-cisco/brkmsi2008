# =============================================================================
# Module: p2p_links — Provider Requirements
# =============================================================================
# Configures point-to-point Ethernet interfaces on both IOS-XR and IOS-XE
# routers. Both providers are required because the backbone contains a mix
# of device types.
# =============================================================================

terraform {
  required_providers {
    iosxr = { source = "CiscoDevNet/iosxr" }
    iosxe = { source = "CiscoDevNet/iosxe" }
  }
}

