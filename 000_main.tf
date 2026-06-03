# =============================================================================
# Root Module — Provider Configuration
# =============================================================================
# Declares all required providers and configures credentials/endpoints for:
#   - BlueCat (IPAM)
#   - IOS-XR routers
#   - IOS-XE routers
#   - Cisco SD-WAN (vManage)
#
# No HTTP backend is configured here — state is managed locally or via
# a separate backend configuration passed at init time.
# =============================================================================

terraform {
  required_providers {
    bluecat = { source = "bluecatlabs/bluecat" }
    iosxr   = { source = "CiscoDevNet/iosxr" }
    sdwan   = { source = "CiscoDevNet/sdwan" }
    iosxe   = { source = "CiscoDevNet/iosxe" }
  }
}


# BlueCat IPAM — manages IPv4/IPv6 address space allocations for the lab
provider "bluecat" {
  server           = "10.0.10.131"
  api_version      = "1"
  transport        = "http"
  port             = "8000"
  username         = "BlueCatGateway"
  encrypt_password = "false"
  password         = "admin"
}

# IOS-XR provider — targets all XR routers filtered from routers.json
provider "iosxr" {
  devices  = local.routers_xr
  username = "admin"
  password = "C!sco123"
  tls      = "false"
}

# IOS-XE provider — targets all XE routers filtered from routers.json
provider "iosxe" {
  devices  = local.routers_xe
  username = "admin"
  password = "C!sco123"
}

# Cisco SD-WAN (vManage) provider — used for SD-WAN policy and device management
provider "sdwan" {
  username = "terraform"
  password = "C!sco123"
  url      = "https://10.20.1.105"
}
