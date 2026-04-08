# Next Steps — Deploying on Your Hardened Server

Your server is secured. Here's what to do next depending on your use case.

---

## Open Required Firewall Ports

Before deploying any application, open the ports it needs:

```bash
sudo ufw allow 80/tcp    # HTTP
sudo ufw allow 443/tcp   # HTTPS
sudo ufw allow 3000/tcp  # Node.js / dev servers (restrict later)
sudo ufw status numbered  # review all rules
```

---

## Install a Web Server

### Nginx (recommended)
```bash
sudo apt install nginx -y
sudo systemctl enable --now nginx
sudo ufw allow 'Nginx Full'
```

### Apache
```bash
sudo apt install apache2 -y
sudo systemctl enable --now apache2
sudo ufw allow 'Apache Full'
```

---

## Get an SSL Certificate (Let's Encrypt)

```bash
sudo apt install certbot python3-certbot-nginx -y
sudo certbot --nginx -d yourdomain.com -d www.yourdomain.com
# Certbot will auto-configure HTTPS and renewal
```

Auto-renewal is set up automatically. Test it:
```bash
sudo certbot renew --dry-run
```

---

## Deploy a Node.js Application

```bash
# Install Node.js (via NodeSource)
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt install nodejs -y
node --version

# Use PM2 to keep your app running
sudo npm install -g pm2
pm2 start app.js --name my-app
pm2 startup      # auto-start on reboot
pm2 save
```

---

## Deploy a Python Application

```bash
sudo apt install python3 python3-pip python3-venv -y

# Create a virtual environment
python3 -m venv /opt/myapp/venv
source /opt/myapp/venv/bin/activate
pip install -r requirements.txt

# Use gunicorn + nginx for production
pip install gunicorn
gunicorn --workers 3 --bind 0.0.0.0:8000 wsgi:app
```

---

## Set Up a systemd Service for Your App

```bash
sudo nano /etc/systemd/system/myapp.service
```

```ini
[Unit]
Description=My Application
After=network.target

[Service]
User=adminuser
WorkingDirectory=/opt/myapp
ExecStart=/opt/myapp/venv/bin/gunicorn --workers 3 --bind 127.0.0.1:8000 wsgi:app
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
```

```bash
sudo systemctl daemon-reload
sudo systemctl enable --now myapp
```

---

## Further Hardening (Advanced)

Once your app is deployed, consider these additional measures:

| Tool | Purpose |
|------|---------|
| `AppArmor` | Mandatory access control for processes |
| `auditd` | System call auditing and compliance |
| `AIDE` | File integrity monitoring |
| `rkhunter` | Rootkit detection |
| `logwatch` | Daily log summary emails |
| `CrowdSec` | Modern collaborative Fail2Ban alternative |

---

## Monitoring

```bash
# Basic resource monitoring
htop                    # CPU, memory, processes
df -h                   # Disk usage
free -h                 # Memory usage
netstat -tulpn          # Open ports and listening services
ss -tulpn               # Modern alternative to netstat

# Watch logs live
sudo journalctl -f
sudo tail -f /var/log/nginx/access.log
```
