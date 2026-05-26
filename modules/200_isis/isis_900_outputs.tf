output "iosxr_isis_process_id_by_device" {
  value = {
    for device, process in iosxr_router_isis.process : device => process.process_id
  }
}
