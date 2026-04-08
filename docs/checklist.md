# Security Verification Checklist

Run through this checklist after every fresh server setup. Each item includes a verification command.

---

## User & Access

- [ ] **Non-root sudo user created**
  ```bash
  id adminuser   # Should show uid, gid, groups including sudo
  ```

- [ ] **Root login via SSH is disabled**
  ```bash
  sshd -T | grep permitrootlogin
  # Expected: permitrootlogin no
  ```

- [ ] **Password authentication is disabled**
  ```bash
  sshd -T | grep passwordauthentication
  # Expected: passwordauthentication no
  ```

- [ ] **SSH key login works for your user**
  ```bash
  # From local machine in a new terminal:
  ssh adminuser@YOUR_SERVER_IP
  # Should connect without password
  ```

---

## Firewall

- [ ] **UFW is active**
  ```bash
  sudo ufw status
  # Expected: Status: active
  ```

- [ ] **Default incoming policy is deny**
  ```bash
  sudo ufw status verbose | grep "Default:"
  # Expected: Default: deny (incoming)
  ```

- [ ] **SSH port 22 is allowed**
  ```bash
  sudo ufw status | grep OpenSSH
  # Expected: OpenSSH   ALLOW IN   Anywhere
  ```

- [ ] **UFW starts on boot**
  ```bash
  sudo systemctl is-enabled ufw
  # Expected: enabled
  ```

---

## System Updates

- [ ] **All packages are up to date**
  ```bash
  sudo apt list --upgradable 2>/dev/null | grep -c upgradable
  # Expected: 0 (or only non-security packages)
  ```

- [ ] **unattended-upgrades is running**
  ```bash
  sudo systemctl is-active unattended-upgrades
  # Expected: active
  ```

---

## Fail2Ban

- [ ] **Fail2Ban is active**
  ```bash
  sudo systemctl is-active fail2ban
  # Expected: active
  ```

- [ ] **SSH jail is enabled**
  ```bash
  sudo fail2ban-client status sshd
  # Expected: Shows "Number of currently banned: N" and jail is active
  ```

- [ ] **Fail2Ban starts on boot**
  ```bash
  sudo systemctl is-enabled fail2ban
  # Expected: enabled
  ```

---

## Server Configuration

- [ ] **Hostname is set correctly**
  ```bash
  hostname
  hostnamectl | grep "Static hostname"
  ```

- [ ] **Timezone is correct**
  ```bash
  timedatectl | grep "Time zone"
  ```

---

## Final Security Check

Run this one-liner to get a quick overview of your security posture:

```bash
echo "=== Security Status ===" && \
echo "Hostname: $(hostname)" && \
echo "Timezone: $(timedatectl | grep 'Time zone' | awk '{print $3}')" && \
echo "UFW: $(sudo ufw status | head -1)" && \
echo "Fail2Ban: $(sudo systemctl is-active fail2ban)" && \
echo "Auto-updates: $(sudo systemctl is-active unattended-upgrades)" && \
echo "Root SSH: $(sshd -T | grep permitrootlogin)" && \
echo "Password auth: $(sshd -T | grep passwordauthentication)"
```

---

## All checks passed?

Your server is hardened and production-ready. See `next-steps.md` to deploy your first application.
