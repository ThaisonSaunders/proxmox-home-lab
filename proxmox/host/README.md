# Host configuration (sanitized)

Reference copies of the Proxmox host's APT repository files after the Part 0 repo switch, rebuilt from the Repositories page in the web UI. They contain no secrets, hostnames or IPs.

| File | State | Why |
|---|---|---|
| `apt-sources/pve-enterprise.sources` | Disabled | Needs a paid subscription |
| `apt-sources/ceph.sources` | Disabled | Ceph enterprise repo; caused 401 errors, Ceph not used |
| `apt-sources/proxmox.sources` | Enabled | Free pve-no-subscription repo |
| `apt-sources/debian.sources` | Enabled | Debian trixie base and security updates |

Storage (installer default, ext4 on LVM, 256 GB NVMe):

| Storage | Type | Use |
|---|---|---|
| `local` | dir | ISOs, container templates, backups |
| `local-lvm` | lvmthin | VM and container disks |

To verify against a live host: `ls /etc/apt/sources.list.d/` and `cat` each file. Sanitize before committing (no hostnames, IPs or emails).

A script that applies the same repo switch and `apt full-upgrade` is in [`scripts/post-install.sh`](../../scripts/post-install.sh). It has not been run on this host. Review it before use.

