#!/usr/bin/env bash
# 06-server-config.sh — Set hostname and timezone
# Usage: sudo bash 06-server-config.sh <hostname> <timezone>
# Example: sudo bash 06-server-config.sh prod-web-01 Asia/Kolkata
set -euo pipefail

[[ $EUID -ne 0 ]] && { echo "Run as root"; exit 1; }

HOSTNAME="${1:-}"
TIMEZONE="${2:-}"

if [[ -z "$HOSTNAME" ]]; then
  read -rp "Enter hostname (e.g. prod-web-01): " HOSTNAME
fi
if [[ -z "$TIMEZONE" ]]; then
  echo "Common timezones: UTC, America/New_York, Europe/London, Asia/Kolkata, Asia/Tokyo"
  read -rp "Enter timezone: " TIMEZONE
fi

echo "[→] Setting hostname to: $HOSTNAME"
hostnamectl set-hostname "$HOSTNAME"
if grep -q "127.0.1.1" /etc/hosts; then
  sed -i "s/127.0.1.1.*/127.0.1.1\t$HOSTNAME/" /etc/hosts
else
  echo -e "127.0.1.1\t$HOSTNAME" >> /etc/hosts
fi

echo "[→] Setting timezone to: $TIMEZONE"
if ! timedatectl set-timezone "$TIMEZONE" 2>/dev/null; then
  echo "[✘] Invalid timezone: $TIMEZONE"
  echo "    List available: timedatectl list-timezones"
  exit 1
fi

echo ""
echo "[✔] Configuration applied:"
hostnamectl
echo ""
timedatectl
