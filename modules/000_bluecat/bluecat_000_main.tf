# =============================================================================
# Module: bluecat — Provider Requirements
# =============================================================================
# Declares BlueCat as the sole required provider for this module.
# IP device configuration (XR/XE) is handled by the p2p_links and isis modules.
# Note: this module is currently disabled in 700_calling_modules.tf because
# IPs are pre-allocated in the data files.
# =============================================================================

terraform {
  required_providers {
    bluecat = { source = "bluecatlabs/bluecat" }
  }
}