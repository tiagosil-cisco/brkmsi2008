terraform {
  required_providers {
    bluecat = { source = "bluecatlabs/bluecat" }
    iosxr   = { source = "CiscoDevNet/iosxr" }
    sdwan   = { source = "CiscoDevNet/sdwan" }
    iosxe   = { source = "CiscoDevNet/iosxe" }
  }
}


provider "bluecat" {
  server           = "10.0.10.131"
  api_version      = "1"
  transport        = "http"
  port             = "8000"
  username         = "BlueCatGateway"
  encrypt_password = "false"
  password         = "admin"
}

provider "iosxr" {
  devices  = local.routers_xr
  username = "admin"
  password = "C!sco123"
  tls      = "false"
}

provider "iosxe" {
  devices  = local.routers_xe
  username = "admin"
  password = "C!sco123"
}

provider "sdwan" {
  username = "terraform"
  password = "C!sco123"
  url      = "https://10.20.1.105"
}