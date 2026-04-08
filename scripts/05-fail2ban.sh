#!/usr/bin/env bash
# 05-fail2ban.sh — Install and configure Fail2Ban
# Usage: sudo bash 05-fail2ban.sh
set -euo pipefail

[[ $EUID -ne 0 ]] && { echo "Run as root"; exit 1; }

echo "[→] Installing Fail2Ban..."
apt-get install -y -qq fail2ban

echo "[→] Writing SSH jail configuration..."
cat > /etc/fail2ban/jail.d/sshd-hardened.conf << 'EOF'
[sshd]
enabled  = true
port     = ssh
maxretry = 5
bantime  = 3600
findtime = 600
logpath  = %(sshd_log)s
backend  = %(sshd_backend)s
EOF

echo "[→] Enabling and starting Fail2Ban..."
systemctl enable --now fail2ban

echo ""
echo "[✔] Fail2Ban active. SSH brute-force protection enabled."
echo ""
echo "[→] Useful commands:"
echo "    sudo fail2ban-client status            # overview of all jails"
echo "    sudo fail2ban-client status sshd       # SSH jail stats + banned IPs"
echo "    sudo fail2ban-client unban <IP>        # unban an IP manually"
echo "    sudo tail -f /var/log/fail2ban.log     # watch bans in real time"
