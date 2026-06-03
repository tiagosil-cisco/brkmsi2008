# BRKMSI-2008 — SRv6 Proof of Concept

**Authors:** Tiago Lugarini Silva & Nigel Gocan  
**Contact:** tiagosil@cisco.com  
**Jump box:** Maple/Services/maple-jumpbox01

This Terraform project automates the full provisioning of a multi-vendor backbone network for the CiscoLive BRKMSI-2008 SRv6 demonstration lab. It configures loopbacks, point-to-point links, IS-IS routing, SRv6 locators, flex-algo, PCE/PCC, iBGP, and L3VPN VRFs across a mix of IOS-XR and IOS-XE routers.

---

## Architecture Overview

```
┌──────────────────────────────────────────────────────────────────────────┐
│                             Root Module                                   │
│  000_main.tf      — Provider configuration                                │
│  100_variables.tf — Device list partitioning (XR vs XE)                  │
│  700_calling_modules.tf — Module orchestration                            │
└──┬─────────────┬──────────────┬────────────┬────────────┬───────────────┘
   │             │              │            │            │
   ▼             ▼              ▼            ▼            ▼
000_bluecat  100_p2p_links  200_isis    300_srv6     400_bgp    500_vrfs
(IPAM*)      (Interfaces)   (IS-IS)     (SRv6/PCE)  (iBGP)    (L3VPN)
```

> \* BlueCat module is disabled by default — IPs are pre-allocated in the data files.

### Module execution order

| Order | Module | Purpose |
|-------|--------|---------|
| 1 | `p2p_links` | Dual-stack Ethernet interface configuration on XR and XE routers |
| 2 | `isis` | IS-IS process, loopbacks, address families, and per-interface metrics |
| 3 | `srv6` | SRv6 locators, IS-IS flex-algo definitions, PCE process, PCC on PEs |
| 4 | `bgp` | iBGP process, VPNv4/v6 address families, PE-to-RR neighbor groups |
| 5 | `vrfs` | L3VPN VRFs, CE-facing interfaces, route policies, BGP VRF peering |

The `isis` module exports IS-IS process IDs via an output that the `srv6` module consumes, avoiding re-reading `backbone.json` and ensuring correct resource ordering.

---

## Repository Structure

```
.
├── 000_main.tf                  # Provider declarations and credentials
├── 100_variables.tf             # Root locals — XR/XE device list split
├── 700_calling_modules.tf       # Module instantiation and dependency chain
├── data/
│   ├── routers.json             # Device inventory (name, host, ios_type, role)
│   ├── backbone_links.json      # P2P link definitions (interfaces, CIDRs, MTU)
│   ├── backbone.json            # Per-router IS-IS, SR, flex-algo, BGP, SRv6 settings
│   ├── general.json             # IPAM view, P2P/loopback supernet CIDRs, project info
│   ├── l3vpn_services.json      # L3VPN VRF definitions and CE interface attachments
│   ├── l3vpn_to_dscp_mapping.json # DSCP to VRF traffic steering (ABF) policy
│   └── sdwan.json               # SD-WAN feature profile and transport configuration
└── modules/
    ├── 000_bluecat/             # BlueCat IPAM module (disabled)
    │   ├── bluecat_000_main.tf
    │   ├── bluecat_005_variable.tf
    │   ├── bluecat_010_ip_block.tf   # IPv4/IPv6 supernet blocks
    │   ├── bluecat_020_ip_network.tf # Per-link /30 and /127 networks
    │   └── bluecat_030_outputs.tf
    ├── 100_p2p_links/           # P2P interface configuration
    │   ├── p2p_000_main.tf
    │   ├── p2p_010_variables.tf
    │   ├── p2p_100_interface_xr.tf   # IOS-XR Ethernet interfaces
    │   └── p2p_150_interface_xe.tf   # IOS-XE Ethernet interfaces
    ├── 200_isis/                # IS-IS routing module
    │   ├── isis_000_main.tf
    │   ├── isis_010_variables.tf
    │   ├── isis_050_loopbacks.tf      # Loopback0 creation (XR + XE)
    │   ├── isis_100_process.tf        # IS-IS process (XR + XE)
    │   ├── isis_200_address_family.tf # IPv4/IPv6 AFs (XR)
    │   ├── isis_300_interfaces.tf     # P2P interface enrollment (XR)
    │   ├── isis_350_int_loopbacks.tf  # Loopback enrollment (XR + XE)
    │   ├── isis_400_interfaces_address_family.tf  # Per-interface metrics (XR)
    │   └── isis_900_outputs.tf        # Process ID output for srv6 module
    ├── 300_srv6/                # SRv6 and PCEP configuration
    │   ├── srv6_000_main.tf
    │   ├── srv6_010_variables.tf
    │   ├── srv6_100_srv6.tf           # SRv6 locator configuration (XR)
    │   ├── srv6_200_isis_af_ipv6_fa.tf # IS-IS IPv6 AF SRv6 locator attachment
    │   ├── srv6_300_isis_flexalgo.tf  # IS-IS flex-algo definitions
    │   ├── srv6_400_pce.tf            # PCE process on designated routers
    │   └── srv6_450_pcc.tf            # PCC on XR PE routers
    ├── 400_bgp/                 # iBGP configuration
    │   ├── bgp_000_main.tf
    │   ├── bgp_010_variables.tf
    │   ├── bgp_100_router_bgp.tf      # BGP process (XR + XE)
    │   ├── bgp_200_address_family.tf  # VPNv4/VPNv6 unicast AFs (XR)
    │   └── bgp_350_neighbors.tf       # Neighbor groups and PE-RR peering
    └── 500_vrfs/                # L3VPN VRF configuration
        ├── vrf_000_main.tf
        ├── vrf_010_variables.tf
        ├── vrf_100_vrfs.tf            # VRF creation with route targets (XR + XE)
        ├── vrf_200_interfaces.tf      # CE-facing interfaces placed in VRFs (XR)
        ├── vrf_400_route_policies.tf  # RPL_ALLOW_ALL route policy (XR PEs)
        ├── vrf_500_bgp_vrf.tf         # BGP VRF context with CE neighbors (XR)
        ├── vrf_600_bgp_vrf_af.tf      # BGP VRF IPv4 AF + SRv6 locator binding (XR)
        └── vrf_700_bgp_vrf_neighbor.tf # BGP VRF neighbor AF + route policies (XR)
```

---

## Data Files

All network intent lives in JSON files under `data/`. Terraform reads these at plan time — no `.tfvars` files are needed.

### `data/routers.json`

Device inventory consumed by provider configuration and module locals.

```json
[
  { "name": "R1", "host": "10.0.17.101:57344", "ios_type": "iosxr", "role": "PE" },
  { "name": "R6", "host": "10.0.17.106:57344", "ios_type": "iosxe", "role": "PE" }
]
```

| Field | Description |
|-------|-------------|
| `name` | Device hostname used as the Terraform `device` key |
| `host` | gRPC/RESTCONF endpoint (`<ip>:<port>`) |
| `ios_type` | `iosxr` or `iosxe` — controls which provider targets the device |
| `role` | `PE`, `P`, `RR`, or `PCE` — used in module filter expressions |

### `data/backbone_links.json`

Point-to-point link definitions. Each key is a numeric link ID.

```json
{
  "1": {
    "side_a": "R1", "side_b": "R2",
    "side_a_interface": "GigabitEthernet0/0/0/8",
    "side_b_interface": "GigabitEthernet0/0/0/8",
    "mtu_a": 9000, "mtu_b": 9000,
    "bandwidth": 1000000, "delay": 10,
    "ipv4_p2p": "10.201.52.0/30",
    "ipv6_p2p": "fcaa:aa00::/127"
  }
}
```

Side A gets host index `.1` / `::0`; side B gets `.2` / `::1`.

### `data/backbone.json`

Per-router configuration keyed by device name. Includes:
- `general` — loopback IPs, ios_type, role
- `isis` — NET address
- `srv6.locators` — per-locator name, prefix, algorithm, micro-segment behavior

Also contains global settings: `general.bgp.as_number`, `general.isis.isis_process_id`, `general.flex_algos` (list of flex-algo definitions), `general.isis.affinity_maps`.

### `data/l3vpn_services.json`

L3VPN service catalogue. Each VRF entry lists the PE nodes it appears on and the CE-facing links per node.

```json
{
  "vrfs": [{
    "vrf": "MPLS_BRONZE",
    "rt_asn2_index": 301,
    "nodes": [{
      "router": "R1",
      "srv6_locator": "MPLS_BRONZE",
      "redistribute_connected": true,
      "links": [{ "name": "...", "interface_type": "TenGigE", ... }]
    }]
  }]
}
```

---

## Providers

| Provider | Source | Purpose |
|----------|--------|---------|
| `bluecat` | `bluecatlabs/bluecat` | IPv4/IPv6 IPAM via BlueCat Gateway API |
| `iosxr` | `CiscoDevNet/iosxr` | gRPC-based configuration of IOS-XR devices |
| `iosxe` | `CiscoDevNet/iosxe` | RESTCONF-based configuration of IOS-XE devices |
| `sdwan` | `CiscoDevNet/sdwan` | Cisco SD-WAN (vManage) policy and device management |

---

## Prerequisites

- Terraform >= 1.3
- Network reachability to:
  - IOS-XR/XE routers: `10.0.17.x:57344`
  - vManage: `10.20.1.105`
  - BlueCat Gateway: `10.0.10.131:8000` (only if bluecat module is re-enabled)

---

## Usage

### Initialize

```bash
terraform init
```

### Plan and apply

```bash
terraform plan
terraform apply
```

### Target a single module

```bash
terraform apply -target=module.p2p_links
terraform apply -target=module.isis
terraform apply -target=module.srv6
terraform apply -target=module.bgp
terraform apply -target=module.vrfs
```

### Destroy

```bash
terraform destroy
```

> **Destroy behavior note:**
> - `iosxr_router_isis.process` and `iosxr_pce` — `delete_mode = "all"`: removes entire config block
> - BGP VRF AF resources — `delete_mode = "all"`: removes the AF block
> - Most interface and BGP resources — `delete_mode = "attributes"`: removes only managed attributes, leaving the underlying object intact

---

## IS-IS Design Notes

| Setting | Value | Reason |
|---------|-------|--------|
| IS type | Level-2-only | Single-level backbone — no L1 adjacencies |
| Metrics (P2P IPv4) | 200 | Standard link cost for SR-MPLS path selection |
| Metrics (P2P IPv6) | 400 | Higher than IPv4 to keep SR-MPLS traffic on IPv4 paths |
| Metrics (loopbacks) | 200 | Same for both IPv4 and IPv6 to keep loopback reachability preferred |
| Microloop avoidance | Enabled (IPv4 only) | IPv6 microloop avoidance pending XR platform validation |
| Router-ID | Loopback0 | Shared with MPLS TE and BGP update-source |
| Wide metrics | Enabled | Required for SR-MPLS and SRv6 TLV support |
| Affinity maps | From backbone.json | Used for flex-algo color bit definitions (e.g. INSECURE = bit 10) |

---

## SRv6 Design Notes

- **uSID (micro-segment) mode** — all locators use `micro_segment_behavior` for compact 32-bit SID representation
- **Multiple locators per router** — algorithm 0 = default SPF; algorithms 133/134/135 = flex-algo (TE, delay, latency)
- **Per-VRF SID allocation** — `alloc_mode_per_vrf = true` assigns one End.DT4 SID per VRF rather than per-prefix
- **PCEP** — PCE process enabled on RR/PCE-role routers; all XR PEs are configured as PCC clients pointing at all PCEs

---

## BGP Design Notes

- Single iBGP AS across the backbone (defined in `backbone.json general.bgp.as_number`)
- Route Reflector (RR) topology — PEs peer only with RRs, not with each other
- Session transport uses **IPv6 loopback addresses** — required for SRv6 VPN next-hop signaling
- Global VPNv4 and VPNv6 unicast AFs enabled on all routers for L3VPN service delivery
- XE PE-to-RR sessions are configured as individual neighbors (XE provider lacks neighbor-group support)

---

## IP Addressing Conventions

| Range | Purpose |
|-------|---------|
| `10.201.52.0/24` | IPv4 P2P supernet (`CLUS2026-P2P-IPv4`) |
| `10.201.53.0/24` | IPv4 loopback supernet (`CLUS2026-LOOPBACK-IPv4`) |
| `FCAA:AA00::/64` | IPv6 P2P supernet (`CLUS2026-P2P-IPv6`) |
| `FCAA:AB00::/64` | IPv6 loopback supernet (`CLUS2026-LOOPBACK-IPv6`) |
| `/30` per link | IPv4 point-to-point subnets |
| `/127` per link | IPv6 point-to-point subnets |
