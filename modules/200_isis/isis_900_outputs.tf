# =============================================================================
# Module: isis — Outputs
# =============================================================================
# Exposes the IS-IS process ID for each XR device so the srv6 module can
# attach SRv6 locators to the correct process without re-reading backbone.json.
# =============================================================================

output "iosxr_isis_process_id_by_device" {
  value = {
    for device, process in iosxr_router_isis.process : device => process.process_id
  }
}
