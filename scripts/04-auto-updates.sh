#!/usr/bin/env bash
# 04-auto-updates.sh — Configure automatic security updates
# Usage: sudo bash 04-auto-updates.sh
set -euo pipefail

[[ $EUID -ne 0 ]] && { echo "Run as root"; exit 1; }

echo "[→] Installing unattended-upgrades..."
apt-get install -y -qq unattended-upgrades apt-listchanges

echo "[→] Writing /etc/apt/apt.conf.d/50unattended-upgrades..."
cat > /etc/apt/apt.conf.d/50unattended-upgrades << 'EOF'
Unattended-Upgrade::Allowed-Origins {
    "${distro_id}:${distro_codename}-security";
    "${distro_id}ESMApps:${distro_codename}-apps-security";
    "${distro_id}ESM:${distro_codename}-infra-security";
};
Unattended-Upgrade::Remove-Unused-Kernel-Packages "true";
Unattended-Upgrade::Remove-New-Unused-Dependencies "true";
Unattended-Upgrade::Remove-Unused-Packages "true";
Unattended-Upgrade::Automatic-Reboot "false";
Unattended-Upgrade::MinimalSteps "true";
EOF

echo "[→] Writing /etc/apt/apt.conf.d/20auto-upgrades..."
cat > /etc/apt/apt.conf.d/20auto-upgrades << 'EOF'
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
APT::Periodic::AutocleanInterval "7";
EOF

echo "[→] Enabling unattended-upgrades service..."
systemctl enable --now unattended-upgrades

echo "[✔] Automatic security updates configured"
echo "[→] Verify with: sudo systemctl status unattended-upgrades"
echo "[→] Dry-run test: sudo unattended-upgrade --dry-run --debug"
