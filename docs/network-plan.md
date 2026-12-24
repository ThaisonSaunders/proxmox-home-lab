# Network plan (placeholders only)

Real addresses are kept out of this public repo. Replace the placeholders in your own private copy.

## Current layout

```mermaid
flowchart LR
  ISP[ISP] --> GW[ISP gateway / router<br/>DHCP + DNS today]
  GW --> PVE[Proxmox host<br/>Beelink Mini S12<br/>static IP]
  GW --> PC[Main PC]
  GW --> DEV[Phones, TVs, IoT]
  PVE -.-> LXC1[Part 1: Pi-hole + Unbound LXC]
  PVE -.-> VM1[Later: Wazuh SIEM rebuild]
```

Solid lines are running today. Dotted lines are planned.

## Addressing

| Item | Value | Notes |
|---|---|---|
| LAN subnet | `<lan-subnet>/24` | ISP gateway default |
| Gateway | `<gateway-ip>` | ISP gateway |
| Router DHCP pool | `<dhcp-start>` to `<dhcp-end>` | Confirm in the gateway UI |
| Proxmox host | `<pve-host-ip>` | Static, outside the DHCP pool, plus a reservation |
| Pi-hole LXC | `<pihole-ip>` | Static, outside the DHCP pool (Part 1) |
| Wazuh | `<wazuh-ip>` | Later (migrating from prior Debian lab) |
| DNS for clients | `<pihole-ip>` | After Part 1; fallback plan below |

## Reserved ranges (suggested)

| Range | Use |
|---|---|
| `<lan-prefix>.2` to `<lan-prefix>.19` | Infrastructure (gateway, Proxmox, Pi-hole) |
| `<lan-prefix>.20` to `<lan-prefix>.49` | Lab VMs and containers |
| DHCP pool | Everything else |

## VLANs (future)

The ISP gateway has no VLAN support, so everything is one flat LAN for now. This plan is for when a VLAN-capable router or switch is added.

| VLAN ID | Name | Subnet | Purpose |
|---|---|---|---|
| `<vlan-id-mgmt>` | MGMT | `<mgmt-subnet>/24` | Proxmox UI, SSH, switch management |
| `<vlan-id-lab>` | LAB | `<lab-subnet>/24` | Lab VMs and containers |
| `<vlan-id-trusted>` | TRUSTED | `<trusted-subnet>/24` | PCs and phones |
| `<vlan-id-iot>` | IOT | `<iot-subnet>/24` | TVs and smart devices, internet only |

## DNS plan (Part 1)

- Pi-hole as the network DNS server, Unbound as its recursive resolver.
- Handle IPv6 so devices can't bypass Pi-hole through ISP IPv6 DNS.
- Fallback: if the Proxmox host is down, point DHCP DNS back at the gateway until it's restored.

## Rules

- No real IPs, hostnames, MAC addresses or emails in this repo.
- Any change to the live network (DHCP, DNS, IPv6) is planned here first and confirmed before it's made.
