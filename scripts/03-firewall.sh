#!/usr/bin/env bash
# 03-firewall.sh — Configure UFW firewall
# Usage: sudo bash 03-firewall.sh
set -euo pipefail

[[ $EUID -ne 0 ]] && { echo "Run as root"; exit 1; }

echo "[→] Installing UFW..."
apt-get install -y -qq ufw

echo "[→] Setting default policies (deny incoming, allow outgoing)..."
ufw --force reset
ufw default deny incoming
ufw default allow outgoing

echo "[→] Allowing SSH (port 22)..."
ufw allow OpenSSH

echo "[→] Enabling UFW..."
ufw --force enable

echo ""
echo "[✔] Firewall active. Current rules:"
ufw status verbose

echo ""
echo "[→] To allow additional ports when deploying apps:"
echo "    sudo ufw allow 80/tcp   # HTTP"
echo "    sudo ufw allow 443/tcp  # HTTPS"
echo "    sudo ufw allow 3000/tcp # Node.js apps"
echo "    sudo ufw status numbered  # list all rules"
echo "    sudo ufw delete <N>       # remove a rule by number"
