# Proxmox Home Lab: Part 0

> **Status: Part 0 complete.**
> Part 0 (foundation) of the **Secure and Private Setup** series. No IP addresses, email addresses, credentials, or location details are stored in this repo.

**Links:** [YouTube](https://www.youtube.com/@ThaisonSaunders) · [LinkedIn](https://www.linkedin.com/in/thaison-saunders) · [Medium](https://medium.com/@thaisonsaunders) · [Part 0 write-up on Medium](https://medium.com/@thaisonsaunders/secure-and-private-setup-part-0-installing-proxmox-ve-on-a-beelink-mini-pc-1aee49746599)

## Summary
Built and documented a headless Proxmox VE 9.3 host on a 4-core, 8 GB mini PC. This write-up shows change planning (backup before wipe), installer integrity checks, static IP planning from a read-only LAN scan, and how I recorded failures and fixes. The host is the foundation for later DNS, VPN, and SIEM labs.

## Overview
This host is the base for every later part of the Secure and Private Setup series.

| Item | Value |
|---|---|
| Hardware | Beelink Mini S12, Intel N95 (4 cores), 8 GB RAM, 256 GB NVMe SSD |
| Hypervisor | Proxmox VE 9.3-1, ext4 on LVM |
| Management | Headless: web UI (port 8006) and SSH only |

![Beelink Mini S12 used as the Proxmox host](docs/screenshots/beelink-mini-s12.jpg)

*Beelink Mini S12 (Intel N95, 8 GB RAM, 256 GB NVMe) used as the Proxmox host.*

## Current host state
```mermaid
flowchart LR
    A["Internet"] --> B["Router"]
    B --> C["Proxmox VE 9.3 host"]
    C -.-> D["Part 1: Pi-hole (planned)"]
    C -.-> E["Later: Wazuh SIEM (rebuilding on Proxmox)"]
```
Solid lines are running today. Dotted lines are planned.

The host is a Beelink Mini S12 with 4 x Intel N95 (1 socket), 7.54 GiB RAM, and EFI boot. Repositories are set to no-subscription, and updates were applied over SSH.

**Node summary (redacted)**

![Proxmox node summary](docs/screenshots/node-summary.png)

![Node summary close-up, hostname redacted](docs/screenshots/node-summary-closeup.png)

*Close-up of the node summary after updates, with the hostname redacted.*

**`pveversion`**
```text
root@<host>:~# pveversion
pve-manager/9.3.1/4cbab754a7da645d (running kernel: 7.0.14-30-pve)
```

**`pvesm status` (redacted)**
```text
root@<host>:~# pvesm status
Name         Type     Status           Total (KiB)     Used (KiB)  Available (KiB)        %
local         dir     active              71138456        5687892         61791200    8.00%
local-lvm lvmthin     active             148443136              0        148443136    0.00%
```

## Steps and status
| # | Step | Date | Status |
|---|---|---|---|
| 1 | Backed up and wiped the prior Debian lab server (including earlier Wazuh SIEM deployment) to rebuild cleanly on Proxmox VE | Nov 14, 2026 | Done |
| 2 | Downloaded the Proxmox VE ISO and verified its SHA256 hash | Nov 14 and Nov 29, 2026 | Done |
| 3 | Flashed the ISO to a USB stick and verified the write by reading back the hash | Nov 29, 2026 | Done |
| 4 | Installed Proxmox VE 9.3-1 on the Beelink (Terminal UI installer, ext4, whole NVMe disk) | Nov 29, 2026 | Done |
| 5 | Set a static host IP after a read-only ping and ARP scan of the LAN found it unused and outside the likely DHCP pool | Nov 29, 2026 | Done |
| 6 | Reserved the static IP in the router so DHCP never hands it out | Nov 29, 2026 | Done |
| 7 | First login to the web UI on port 8006 | Nov 29, 2026 | Done |
| 8 | Disabled the enterprise repos (pve-enterprise and ceph) and enabled the free no-subscription repository | Nov 29, 2026 | Done |
| 9 | Ran `apt update` and `apt full-upgrade` over SSH | Nov 29, 2026 | Done |

**Step 4: Installer summary (redacted)**

![Proxmox VE installer summary with personal and network details redacted](docs/screenshots/installer-summary.jpg)

*Proxmox VE 9.3-1 installer summary. Timezone, email, hostname, and network addresses are redacted.*

**Step 8: APT repositories**

![APT Repositories with enterprise repos disabled and no-subscription enabled](docs/screenshots/apt-repositories.png)

*Enterprise repositories disabled; the free no-subscription repository enabled.*

## Key decisions
| Decision | Choice | Reason |
|---|---|---|
| Hypervisor | Proxmox VE | Free, runs VMs and LXC containers, widely used in home labs and small businesses |
| Filesystem | ext4 | Single disk and 8 GB RAM. ZFS needs more RAM and gives no redundancy on one drive |
| Static IP | Outside the DHCP pool | Chosen from a read-only LAN scan so it can't clash with DHCP clients |
| Installer mode | Terminal UI, no serial console | The Beelink has no serial port; the box runs headless and is managed over the network |
| Integrity | SHA256 check on download and USB readback | Catches partial downloads and bad writes |

## Troubleshooting

### 1. Partial ISO download
- **Symptom:** The first download of the Proxmox VE ISO (the earlier 9.2-1 release) stopped at about 91 MB. The file was still there and looked like a normal download.
- **Cause:** The transfer was interrupted before it finished, leaving a truncated ISO.
- **Fix:** Resumed the download with `curl.exe -L --retry 10 -C - -o proxmox-ve_9.2-1.iso <url>`, then checked it with `Get-FileHash -Algorithm SHA256`. The hash matched the official checksum.
- **Prevention:** Check the file size and SHA256 hash of every ISO before using it. A partial file can look fine.

### 2. USB flash script stopped on a number-format bug
- **Symptom:** The first attempt to write the ISO to the USB stick stopped because the flash script hit a number-format error.
- **Cause:** A bug in the flash script's number handling.
- **Fix:** Fixed the script and re-ran it. Read the written image back from the USB and its SHA256 hash matched the ISO.
- **Prevention:** Verify every USB write by reading it back and comparing hashes, so a failed or partial write is caught before booting from it.

### 3. Booted the wrong device (GNU Hurd)
- **Symptom:** On first boot the Beelink started from the wrong device and landed in a GNU Hurd environment where the USB keyboard did not work.
- **Cause:** The firmware booted another device instead of the Proxmox USB stick.
- **Fix:** Pressed F7 to enter the BIOS, went to Save & Exit, and used Boot Override to pick the Proxmox USB stick, which started the installer.
- **Prevention:** On the first boot, use Boot Override and pick the USB stick by name instead of relying on the default boot order.

## Skills this demonstrates
- **Linux and hypervisor admin:** installed and configured a headless Proxmox VE host.
- **Change control:** backed up and wiped the old system before the reinstall.
- **Integrity and verification:** checked SHA256 on the ISO and on the USB write.
- **Network operations:** ran a read-only ping and ARP scan, set a static IP outside DHCP, and added a DHCP reservation.
- **Documentation:** kept dated steps, decisions with reasons, and a record of what broke.

## In this repo
- [docs/network-plan.md](docs/network-plan.md): addressing and DNS plan, placeholders only
- [proxmox/host/](proxmox/host/): sanitized APT sources after the no-subscription switch
- [scripts/post-install.sh](scripts/post-install.sh): automates the repo switch and `apt full-upgrade` for a fresh host. It has not been run on this host; the steps above were done by hand. Review it before use.

## Up next: Part 1, Pi-hole
- Run Pi-hole in a container on Proxmox to block ads and trackers for the whole house.
- Add encrypted upstream DNS (Unbound or DNS over HTTPS).
- Test on one device first, then point the whole network at it.
