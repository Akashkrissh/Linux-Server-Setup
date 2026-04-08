# Manual Server Hardening Guide

A complete step-by-step walkthrough for securing a fresh Ubuntu 22.04 VPS. Run each command exactly as shown, in order.

---

## Prerequisites

- A fresh Ubuntu 22.04 LTS server (DigitalOcean, AWS, Linode, Vultr, etc.)
- Root or initial sudo access
- A local machine with a terminal

---

## Step 1 — Connect and Create a Sudo User

Connect to your server as root:

```bash
ssh root@YOUR_SERVER_IP
```

Create a new admin user (replace `adminuser` with your preferred name):

```bash
adduser adminuser
usermod -aG sudo adminuser
```

Verify sudo access:

```bash
su - adminuser
sudo whoami
# Expected output: root
```

**Why:** Running as root is dangerous. Any mistake or compromised session has full system access. A named sudo user requires explicit privilege escalation.

---

## Step 2 — SSH Key-Based Authentication

**On your local machine**, generate an ED25519 key pair:

```bash
ssh-keygen -t ed25519 -C "your@email.com"
# Accept default path: ~/.ssh/id_ed25519
# Set a strong passphrase
```

Copy your public key to the server:

```bash
ssh-copy-id -i ~/.ssh/id_ed25519.pub adminuser@YOUR_SERVER_IP
```

**Test the key login in a new terminal** before making any further changes:

```bash
ssh adminuser@YOUR_SERVER_IP
# Should log in without a password prompt
```

Now disable password authentication on the server:

```bash
sudo nano /etc/ssh/sshd_config
```

Set these values (uncomment if necessary):

```
PermitRootLogin no
PasswordAuthentication no
PubkeyAuthentication yes
MaxAuthTries 3
LoginGraceTime 60
X11Forwarding no
```

Validate and restart SSH:

```bash
sudo sshd -t          # validate config — must show no errors
sudo systemctl restart ssh
```

**Why:** Password authentication is vulnerable to brute-force attacks. ED25519 keys are cryptographically stronger than any password. Disabling root login removes the most targeted account.

---

## Step 3 — UFW Firewall

```bash
sudo apt install ufw -y
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow OpenSSH    # ALWAYS do this before enabling!
sudo ufw enable
sudo ufw status verbose
```

Later, when deploying applications:

```bash
sudo ufw allow 80/tcp    # HTTP
sudo ufw allow 443/tcp   # HTTPS
```

**Why:** Default-deny means every port is blocked unless explicitly allowed. This dramatically reduces your attack surface.

---

## Step 4 — Automatic Security Updates

```bash
sudo apt update && sudo apt upgrade -y
sudo apt install unattended-upgrades -y
sudo dpkg-reconfigure -plow unattended-upgrades
sudo systemctl enable --now unattended-upgrades
```

Verify it's running:

```bash
sudo systemctl status unattended-upgrades
```

**Why:** Most breaches exploit known CVEs that already have patches. Automation ensures you're never running vulnerable software due to a forgotten update.

---

## Step 5 — Fail2Ban

```bash
sudo apt install fail2ban -y
sudo cp /etc/fail2ban/jail.conf /etc/fail2ban/jail.local
sudo nano /etc/fail2ban/jail.local
```

Under the `[sshd]` section, ensure:

```ini
[sshd]
enabled  = true
port     = ssh
maxretry = 5
bantime  = 3600
findtime = 600
```

Enable and start:

```bash
sudo systemctl enable --now fail2ban
sudo fail2ban-client status sshd
```

**Why:** Even with key-based auth, bots will hammer your SSH port. Fail2Ban auto-bans IPs that fail too many times, reducing noise and load.

---

## Step 6 — Hostname and Timezone

```bash
# Set a meaningful hostname
sudo hostnamectl set-hostname prod-web-01

# Update /etc/hosts
sudo nano /etc/hosts
# Change the 127.0.1.1 line to:
# 127.0.1.1   prod-web-01

# Set correct timezone
timedatectl list-timezones | grep Asia
sudo timedatectl set-timezone Asia/Kolkata
timedatectl
```

**Why:** Correct timestamps in logs are critical for incident investigation. Meaningful hostnames help when managing multiple servers.

---

## Step 7 — Service Management Cheatsheet

```bash
# Check service status
sudo systemctl status ssh

# Start / Stop / Restart
sudo systemctl start nginx
sudo systemctl stop nginx
sudo systemctl restart nginx
sudo systemctl reload nginx   # reload config without downtime

# Enable/disable at boot
sudo systemctl enable fail2ban
sudo systemctl disable apache2

# List running services
sudo systemctl list-units --type=service --state=running

# View failed services
sudo systemctl --failed
```

---

## Step 8 — Log Inspection

```bash
# Live system logs
sudo journalctl -f

# Logs for a specific service
sudo journalctl -u ssh --since "1 hour ago"

# Error-level logs only
sudo journalctl -p err

# Key log files
sudo tail -f /var/log/auth.log       # SSH login attempts
sudo tail -f /var/log/syslog         # General system events
sudo tail -f /var/log/fail2ban.log   # Bans and unbans
sudo tail -f /var/log/ufw.log        # Firewall events

# Find failed SSH attempts
sudo grep "Failed password" /var/log/auth.log
sudo grep "Invalid user" /var/log/auth.log
```

---

## Step 9 — Verify Everything

See `checklist.md` for the full verification checklist.

Quick verification commands:

```bash
sudo ufw status verbose                  # Firewall rules
sudo fail2ban-client status sshd        # Fail2Ban status
sudo systemctl is-enabled fail2ban ufw unattended-upgrades
sshd -T | grep -E "permitroot|passwordauth|pubkey"
timedatectl                             # Timezone
hostname                                # Hostname
```
