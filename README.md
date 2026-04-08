# Linux Server Hardening and Security Setup

## Project Overview
This project demonstrates how to secure a freshly provisioned Ubuntu server by implementing essential security best practices required for production environments. The objective is to transform a default server into a hardened, secure system suitable for deploying applications.

---

## Objectives
- Secure the server against common vulnerabilities and attack vectors  
- Implement key-based SSH authentication  
- Configure firewall and intrusion prevention mechanisms  
- Automate system updates and security patches  
- Establish foundational server administration practices  

---

## Technology Stack
- Operating System: Ubuntu (20.04 / 22.04)  
- Tools:
  - OpenSSH
  - UFW (Uncomplicated Firewall)
  - Fail2Ban
  - unattended-upgrades
  - systemctl
  - journalctl  

---

## Implementation

### 1. User Setup
Create a non-root user and grant sudo privileges:

```bash
adduser <username>
usermod -aG sudo <username>
```

---

### 2. SSH Configuration
Generate an SSH key pair on the local machine:

```bash
ssh-keygen
```

Copy the public key to the server:

```bash
ssh-copy-id <username>@<server-ip>
```

Modify SSH configuration:

```bash
sudo nano /etc/ssh/sshd_config
```

Update the following settings:

```
PasswordAuthentication no
PermitRootLogin no
```

Restart SSH service:

```bash
sudo systemctl restart ssh
```

---

### 3. Firewall Configuration (UFW)
Allow SSH access and enable the firewall:

```bash
sudo ufw allow OpenSSH
sudo ufw enable
sudo ufw status
```

---

### 4. System Updates and Automation
Update system packages:

```bash
sudo apt update && sudo apt upgrade -y
```

Install and configure automatic updates:

```bash
sudo apt install unattended-upgrades
sudo dpkg-reconfigure unattended-upgrades
```

---

### 5. Intrusion Prevention (Fail2Ban)
Install and enable Fail2Ban:

```bash
sudo apt install fail2ban
sudo systemctl enable fail2ban
sudo systemctl start fail2ban
```

---

### 6. Server Configuration
Set timezone:

```bash
timedatectl set-timezone <Region/City>
```

Set hostname:

```bash
hostnamectl set-hostname <server-name>
```

---

### 7. Service Management
Basic service management commands:

```bash
sudo systemctl status <service>
sudo systemctl start <service>
sudo systemctl stop <service>
sudo systemctl enable <service>
```

---

### 8. Log Inspection
View system logs:

```bash
journalctl -xe
```

Common log files:

```
/var/log/syslog
/var/log/auth.log
```

---

## Security Checklist
- Non-root user created with sudo privileges  
- SSH key-based authentication enabled  
- Password-based authentication disabled  
- Root login disabled  
- Firewall enabled with restricted access  
- System packages updated  
- Automatic security updates configured  
- Fail2Ban installed and active  
- Timezone and hostname configured  
- Logs verified  

---

## Learning Outcomes
- Secure Linux servers for production use  
- Configure SSH for secure remote access  
- Manage users and permissions  
- Implement firewall and intrusion prevention  
- Automate updates and maintenance  
- Monitor logs and system activity  

---

## Use Cases
- Deployment of secure backend services  
- Cloud infrastructure setup  
- DevOps and system administration practice  
- Hosting applications on VPS  

---

## References
- https://ubuntu.com/server/docs  
- https://www.digitalocean.com/community/tutorials  
- https://www.fail2ban.org/wiki/index.php/Main_Page  

---
