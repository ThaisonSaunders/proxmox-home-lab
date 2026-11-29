# Proxmox Home Lab: Part 0

> **Status: Part 0 complete.** Private repo. Not published yet.
> Part 0 (foundation) of the **Secure and Private Setup** series. No IP addresses, email addresses, credentials, or location details are stored in this repo.

## Overview
Turned a Beelink Mini S12 mini PC into a headless Proxmox VE hypervisor. This host is the base for the rest of the series (Pi-hole, WireGuard VPN, and later a Wazuh SIEM VM and Docker).

| Item | Value |
|---|---|
| Hardware | Beelink Mini S12, Intel N100 (4 cores), 8 GB RAM, 256 GB NVMe SSD |
| Hypervisor | Proxmox VE 9.3-1 |
| Filesystem | ext4 on LVM (installer default layout) |
| Addressing | Static IPv4 on the home LAN, chosen outside the router's DHCP pool |
| Management | Headless: web UI (port 8006) and SSH only |

## Steps and status
| # | Step | Date | Status |
|---|---|---|---|
| 1 | Backed up and wiped the old Debian install (OpenClaw, Wazuh, Nexus removed) | Nov 14, 2026 | Done |
| 2 | Downloaded the Proxmox VE ISO and verified its SHA256 hash | Nov 14 and Nov 29, 2026 | Done |
| 3 | Flashed the ISO to a USB stick and verified the write by reading back the hash | Nov 29, 2026 | Done |
| 4 | Installed Proxmox VE 9.3-1 on the Beelink (Terminal UI installer, ext4, whole NVMe disk) | Nov 29, 2026 | Done |
| 5 | Set a static host IP after a read-only ping and ARP scan of the LAN found it unused and outside the likely DHCP pool | Nov 29, 2026 | Done |
| 6 | Reserved the static IP in the router so DHCP never hands it out | Nov 29, 2026 | Done |
| 7 | First login to the web UI on port 8006 | Nov 29, 2026 | Done |
| 8 | Switched to the free no-subscription update repository | Nov 29, 2026 | Done |
| 9 | Ran first updates | Nov 29, 2026 | Done |

## Key decisions
| Decision | Choice | Reason |
|---|---|---|
| Hypervisor | Proxmox VE | Free, runs VMs and LXC containers, widely used in home labs and small businesses |
| Filesystem | ext4 | Single disk and 8 GB RAM. ZFS needs more RAM and gives no redundancy on one drive |
| Static IP | Outside the DHCP pool | Chosen from a read-only LAN scan so it can't clash with DHCP clients |
| Installer mode | Terminal UI, no serial console | The Beelink has no serial port; the box runs headless and is managed over the network |
| Integrity | SHA256 check on download and USB readback | Catches partial downloads and bad writes |

## Lessons and troubleshooting
- A partial ISO download can look fine. Always check the size and hash.
- The first USB flash script stopped on a number-format bug; fixed and re-run, and the readback hash matched.
- Booted the wrong device first and landed in a GNU Hurd environment with no working USB keyboard. Picking the Proxmox USB from the F7 boot menu fixed it.

## Draft resume bullet
- Deployed Proxmox VE 9.3 on an Intel N100 mini PC as a headless home lab hypervisor, verifying installer integrity with SHA256, planning static IP addressing outside the DHCP pool from a LAN scan, and choosing ext4 on LVM to fit 8 GB of RAM.

## Up next: Part 1, Pi-hole
- Run Pi-hole in a container on Proxmox to block ads and trackers for the whole house.
- Add encrypted upstream DNS (Unbound or DNS over HTTPS).
- Test on one device first, then point the whole network at it.
