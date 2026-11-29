# Proxmox Home Lab: Part 0

> **Status: Part 0 complete.**
> Part 0 (foundation) of the **Secure and Private Setup** series. No IP addresses, email addresses, credentials, or location details are stored in this repo.

## Summary
Built and documented a headless Proxmox VE 9.3 host on a 4-core, 8 GB mini PC. This write-up shows change planning (backup before wipe), installer integrity checks, static IP planning from a read-only LAN scan, and how I recorded failures and fixes. The host is the foundation for later DNS, VPN, and SIEM labs.

## Overview
This host is the base for every later part of the Secure and Private Setup series.

| Item | Value |
|---|---|
| Hardware | Beelink Mini S12, Intel N100 (4 cores), 8 GB RAM, 256 GB NVMe SSD |
| Hypervisor | Proxmox VE 9.3-1, ext4 on LVM |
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
- **Fix:** Opened the one-time boot menu with F7 and picked the Proxmox USB stick, which started the installer.
- **Prevention:** Use the F7 boot menu and pick the USB stick by name on the first boot, instead of relying on the default boot order.

## Skills this demonstrates
- **Linux and hypervisor admin:** installed and configured a headless Proxmox VE host.
- **Change control:** backed up and wiped the old system before the reinstall.
- **Integrity and verification:** checked SHA256 on the ISO and on the USB write.
- **Network operations:** ran a read-only ping and ARP scan, set a static IP outside DHCP, and added a DHCP reservation.
- **Documentation:** kept dated steps, decisions with reasons, and a record of what broke.

## Up next: Part 1, Pi-hole
- Run Pi-hole in a container on Proxmox to block ads and trackers for the whole house.
- Add encrypted upstream DNS (Unbound or DNS over HTTPS).
- Test on one device first, then point the whole network at it.
