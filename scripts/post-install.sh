#!/usr/bin/env bash
# post-install.sh - base setup for a fresh Proxmox VE 9 (Debian trixie) home lab host.
# Automates the manual steps from Part 0:
#   1. Disable the enterprise repos (pve-enterprise, ceph enterprise)
#   2. Enable the pve-no-subscription repo
#   3. apt update + full-upgrade
# Usage (as root on the Proxmox host):  bash post-install.sh
# Review before running. Safe to re-run: it backs up files and only changes repo state.
set -euo pipefail

SRC_DIR=/etc/apt/sources.list.d
BACKUP_DIR=/root/apt-sources-backup-$(date +%Y%m%d-%H%M%S)

[[ $EUID -eq 0 ]] || { echo "Run as root."; exit 1; }
command -v pveversion >/dev/null || { echo "This does not look like a Proxmox host."; exit 1; }

CODENAME=$(. /etc/os-release && echo "$VERSION_CODENAME")
echo "Proxmox: $(pveversion)  Debian codename: $CODENAME"

echo "Backing up $SRC_DIR to $BACKUP_DIR"
mkdir -p "$BACKUP_DIR"
cp -a "$SRC_DIR"/. "$BACKUP_DIR"/

disable_deb822() {
  local f="$1"
  [[ -f "$f" ]] || return 0
  if grep -q '^Enabled:' "$f"; then
    sed -i 's/^Enabled:.*/Enabled: no/' "$f"
  else
    echo "Enabled: no" >> "$f"
  fi
  echo "Disabled $f"
}

# 1. Enterprise repos need a paid subscription (otherwise apt returns 401 Unauthorized)
disable_deb822 "$SRC_DIR/pve-enterprise.sources"
disable_deb822 "$SRC_DIR/ceph.sources"

# 2. Free no-subscription repo
if ! grep -rqs 'pve-no-subscription' "$SRC_DIR"; then
  cat > "$SRC_DIR/proxmox.sources" <<SRC
Types: deb
URIs: http://download.proxmox.com/debian/pve
Suites: $CODENAME
Components: pve-no-subscription
Signed-By: /usr/share/keyrings/proxmox-archive-keyring.gpg
SRC
  echo "Added pve-no-subscription repo"
else
  # Present but switched off (Enabled: no) would leave the host with no working PVE repo
  while IFS= read -r f; do
    if [[ "$f" == *.sources ]] && grep -q '^Enabled: *no' "$f"; then
      sed -i 's/^Enabled:.*/Enabled: yes/' "$f"
      echo "Re-enabled pve-no-subscription in $f"
    fi
  done < <(grep -rlsF 'pve-no-subscription' "$SRC_DIR")
  echo "pve-no-subscription already present"
fi

# 3. Patch the host (full-upgrade, because plain upgrade can hold back Proxmox packages)
apt update
DEBIAN_FRONTEND=noninteractive apt -y full-upgrade

echo
echo "Done. Check: pveversion; pvesm status"
echo "Reboot if a new kernel was installed (compare 'uname -r' with the newest pve kernel)."

























































