#!/usr/bin/env bash
# 02-ssh-hardening.sh — Harden SSH configuration
# Usage: sudo bash 02-ssh-hardening.sh
# WARNING: Ensure your SSH public key is already on the server before running!
set -euo pipefail

[[ $EUID -ne 0 ]] && { echo "Run as root"; exit 1; }

SSHD_CONFIG="/etc/ssh/sshd_config"
BACKUP="${SSHD_CONFIG}.bak.$(date +%Y%m%d-%H%M%S)"

echo "[→] Backing up sshd_config to $BACKUP"
cp "$SSHD_CONFIG" "$BACKUP"

set_option() {
  local key="$1" value="$2"
  if grep -qE "^#?\s*${key}" "$SSHD_CONFIG"; then
    sed -i "s|^#\?\s*${key}.*|${key} ${value}|" "$SSHD_CONFIG"
  else
    echo "${key} ${value}" >> "$SSHD_CONFIG"
  fi
}

echo "[→] Applying hardened SSH settings..."
set_option "PermitRootLogin"        "no"
set_option "PasswordAuthentication" "no"
set_option "PubkeyAuthentication"   "yes"
set_option "AuthorizedKeysFile"     ".ssh/authorized_keys"
set_option "X11Forwarding"          "no"
set_option "MaxAuthTries"           "3"
set_option "LoginGraceTime"         "60"
set_option "ClientAliveInterval"    "300"
set_option "ClientAliveCountMax"    "2"
set_option "AllowAgentForwarding"   "no"
set_option "AllowTcpForwarding"     "no"
set_option "PermitEmptyPasswords"   "no"

# Validate config before restarting
if sshd -t; then
  systemctl restart ssh
  echo "[✔] SSH restarted with hardened config"
  echo "[✔] Root login: disabled"
  echo "[✔] Password auth: disabled"
  echo "[!] Test your key-based login in a NEW terminal NOW before closing this session!"
else
  echo "[✘] sshd config validation failed — restoring backup"
  cp "$BACKUP" "$SSHD_CONFIG"
  exit 1
fi
