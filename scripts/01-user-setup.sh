#!/usr/bin/env bash
# 01-user-setup.sh — Create a non-root sudo user
# Usage: sudo bash 01-user-setup.sh <username>
set -euo pipefail

USERNAME="${1:-}"
[[ -z "$USERNAME" ]] && { echo "Usage: sudo bash 01-user-setup.sh <username>"; exit 1; }
[[ $EUID -ne 0 ]] && { echo "Run as root"; exit 1; }

if id "$USERNAME" &>/dev/null; then
  echo "[!] User $USERNAME already exists"
else
  adduser --gecos "" "$USERNAME"
  usermod -aG sudo "$USERNAME"
  echo "[✔] User $USERNAME created with sudo privileges"
fi

# Set up .ssh directory
mkdir -p "/home/$USERNAME/.ssh"
chmod 700 "/home/$USERNAME/.ssh"
touch "/home/$USERNAME/.ssh/authorized_keys"
chmod 600 "/home/$USERNAME/.ssh/authorized_keys"
chown -R "$USERNAME:$USERNAME" "/home/$USERNAME/.ssh"

echo "[✔] .ssh directory prepared for $USERNAME"
echo "[→] Next: add your public key to /home/$USERNAME/.ssh/authorized_keys"
