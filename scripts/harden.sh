#!/usr/bin/env bash
# =============================================================================
# Linux Server Hardening Script — Full Automated Setup
# Target: Ubuntu 22.04 LTS (compatible with 20.04+)
# Usage:  sudo bash harden.sh
# =============================================================================

set -euo pipefail

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
CYAN='\033[0;36m'; BOLD='\033[1m'; NC='\033[0m'

log()  { echo -e "${GREEN}[✔]${NC} $1"; }
warn() { echo -e "${YELLOW}[!]${NC} $1"; }
info() { echo -e "${CYAN}[→]${NC} $1"; }
fail() { echo -e "${RED}[✘]${NC} $1"; exit 1; }

[[ $EUID -ne 0 ]] && fail "Run this script as root: sudo bash harden.sh"

echo -e "\n${BOLD}=== Linux Server Hardening Script ===${NC}\n"

read -rp "Enter new admin username: " NEW_USER
[[ -z "$NEW_USER" ]] && fail "Username cannot be empty"

read -rp "Enter server hostname (e.g. prod-web-01): " NEW_HOSTNAME
[[ -z "$NEW_HOSTNAME" ]] && fail "Hostname cannot be empty"

read -rp "Enter timezone (e.g. Asia/Kolkata) [default: UTC]: " TIMEZONE
[[ -z "$TIMEZONE" ]] && TIMEZONE="UTC"

# ── Step 1: System Update ─────────────────────────────────────────────────────
info "Updating system packages..."
apt-get update -qq && apt-get upgrade -y -qq
log "System packages updated"

# ── Step 2: Create sudo user ──────────────────────────────────────────────────
info "Creating user: $NEW_USER"
if id "$NEW_USER" &>/dev/null; then
  warn "User $NEW_USER already exists, skipping creation"
else
  adduser --gecos "" "$NEW_USER"
  usermod -aG sudo "$NEW_USER"
  log "User $NEW_USER created with sudo privileges"
fi

# Prepare .ssh directory for the new user
USER_HOME="/home/$NEW_USER"
mkdir -p "$USER_HOME/.ssh"
chmod 700 "$USER_HOME/.ssh"
touch "$USER_HOME/.ssh/authorized_keys"
chmod 600 "$USER_HOME/.ssh/authorized_keys"
chown -R "$NEW_USER:$NEW_USER" "$USER_HOME/.ssh"

# ── Step 3: SSH Hardening ─────────────────────────────────────────────────────
info "Hardening SSH configuration..."
SSHD_CONFIG="/etc/ssh/sshd_config"
cp "$SSHD_CONFIG" "${SSHD_CONFIG}.bak.$(date +%Y%m%d)"

set_ssh_option() {
  local key="$1" value="$2"
  if grep -qE "^#?\s*${key}" "$SSHD_CONFIG"; then
    sed -i "s|^#\?\s*${key}.*|${key} ${value}|" "$SSHD_CONFIG"
  else
    echo "${key} ${value}" >> "$SSHD_CONFIG"
  fi
}

set_ssh_option "PermitRootLogin"      "no"
set_ssh_option "PasswordAuthentication" "no"
set_ssh_option "PubkeyAuthentication" "yes"
set_ssh_option "X11Forwarding"        "no"
set_ssh_option "MaxAuthTries"         "3"
set_ssh_option "LoginGraceTime"       "60"
set_ssh_option "ClientAliveInterval"  "300"
set_ssh_option "ClientAliveCountMax"  "2"
set_ssh_option "AuthorizedKeysFile"   ".ssh/authorized_keys"

sshd -t && systemctl restart ssh
log "SSH hardened — password and root login disabled"
warn "Add your public key: ssh-copy-id -i ~/.ssh/id_ed25519.pub ${NEW_USER}@<server-ip>"

# ── Step 4: UFW Firewall ──────────────────────────────────────────────────────
info "Configuring UFW firewall..."
apt-get install -y -qq ufw
ufw --force reset
ufw default deny incoming
ufw default allow outgoing
ufw allow OpenSSH
ufw --force enable
log "UFW enabled — only SSH (port 22) allowed inbound"

# ── Step 5: Automatic Security Updates ───────────────────────────────────────
info "Configuring automatic security updates..."
apt-get install -y -qq unattended-upgrades apt-listchanges

cat > /etc/apt/apt.conf.d/50unattended-upgrades << 'UPGRADES'
Unattended-Upgrade::Allowed-Origins {
    "${distro_id}:${distro_codename}-security";
    "${distro_id}ESMApps:${distro_codename}-apps-security";
    "${distro_id}ESM:${distro_codename}-infra-security";
};
Unattended-Upgrade::Remove-Unused-Kernel-Packages "true";
Unattended-Upgrade::Remove-New-Unused-Dependencies "true";
Unattended-Upgrade::Remove-Unused-Packages "true";
Unattended-Upgrade::Automatic-Reboot "false";
Unattended-Upgrade::Mail "";
Unattended-Upgrade::MinimalSteps "true";
UPGRADES

cat > /etc/apt/apt.conf.d/20auto-upgrades << 'AUTO'
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
APT::Periodic::AutocleanInterval "7";
AUTO

systemctl enable --now unattended-upgrades
log "Automatic security updates configured"

# ── Step 6: Fail2Ban ─────────────────────────────────────────────────────────
info "Installing Fail2Ban..."
apt-get install -y -qq fail2ban

cat > /etc/fail2ban/jail.d/sshd-hardened.conf << 'F2B'
[sshd]
enabled  = true
port     = ssh
maxretry = 5
bantime  = 3600
findtime = 600
logpath  = %(sshd_log)s
backend  = %(sshd_backend)s
F2B

systemctl enable --now fail2ban
log "Fail2Ban active — SSH brute-force protection enabled"

# ── Step 7: Server Configuration ─────────────────────────────────────────────
info "Setting hostname to: $NEW_HOSTNAME"
hostnamectl set-hostname "$NEW_HOSTNAME"
if grep -q "127.0.1.1" /etc/hosts; then
  sed -i "s/127.0.1.1.*/127.0.1.1\t$NEW_HOSTNAME/" /etc/hosts
else
  echo -e "127.0.1.1\t$NEW_HOSTNAME" >> /etc/hosts
fi

info "Setting timezone to: $TIMEZONE"
timedatectl set-timezone "$TIMEZONE"
log "Hostname ($NEW_HOSTNAME) and timezone ($TIMEZONE) configured"

# ── Step 8: Verification ──────────────────────────────────────────────────────
echo -e "\n${BOLD}${GREEN}=== Hardening Complete ===${NC}\n"
echo -e "  ${GREEN}✔${NC} Sudo user created:     $NEW_USER"
echo -e "  ${GREEN}✔${NC} SSH password auth:     disabled"
echo -e "  ${GREEN}✔${NC} SSH root login:        disabled"
echo -e "  ${GREEN}✔${NC} UFW firewall:          active (SSH only)"
echo -e "  ${GREEN}✔${NC} Auto security updates: enabled"
echo -e "  ${GREEN}✔${NC} Fail2Ban:              active"
echo -e "  ${GREEN}✔${NC} Hostname:              $NEW_HOSTNAME"
echo -e "  ${GREEN}✔${NC} Timezone:              $TIMEZONE"

echo -e "\n${YELLOW}⚠  REQUIRED NEXT STEPS:${NC}"
echo -e "  1. On your local machine, run:"
echo -e "     ${CYAN}ssh-copy-id -i ~/.ssh/id_ed25519.pub ${NEW_USER}@<server-ip>${NC}"
echo -e "  2. Test login in a NEW terminal:"
echo -e "     ${CYAN}ssh ${NEW_USER}@<server-ip>${NC}"
echo -e "  3. Only close this session after confirming key login works.\n"
