# Hype Panel Installation Script

## 📋 System Requirements

- **Operating System**: Debian 10+ or Ubuntu 18.04+ LTS
- **RAM**: Minimum 2GB (4GB recommended)
- **Storage**: Minimum 20GB SSD
- **Network**: Internet connection for package downloads

## 🚀 Quick Installation

### One-line Installation (Recommended)

```bash
curl -fsSL https://raw.githubusercontent.com/yourusername/hype-panel/main/installer/install.sh | sudo bash
```

### Manual Installation

1. **Download the script:**
```bash
wget https://raw.githubusercontent.com/yourusername/hype-panel/main/installer/install.sh
chmod +x install.sh
```

2. **Run the installer:**
```bash
sudo ./install.sh
```

## ⚙️ What the Script Does

1. **System Updates**: Updates all system packages
2. **Dependency Installation**: Installs Node.js, Docker, Docker Compose, and other required packages
3. **Security Setup**: Configures firewall (UFW) and Fail2Ban
4. **Panel Setup**: Downloads and configures Hype Panel
5. **Service Deployment**: Starts all services using Docker Compose
6. **Completion**: Displays access information and next steps

## 🔧 Post-Installation

### Access Information

After installation, you'll see:
- **Web Interface**: `http://YOUR_SERVER_IP:3000`
- **API Endpoint**: `http://YOUR_SERVER_IP:3001`
- **Default Credentials**: 
  - Username: `admin@example.com`
  - Password: `admin123`

### Managing Services

```bash
# Navigate to installation directory
cd /opt/hype-panel

# Start services
docker-compose up -d

# Stop services
docker-compose down

# View logs
docker-compose logs

# Restart specific service
docker-compose restart backend
```

### Configuration Files

- **Main Config**: `/opt/hype-panel/backend/.env`
- **Docker Compose**: `/opt/hype-panel/docker-compose.yml`
- **Logs**: Docker container logs (use `docker-compose logs`)

## 🔒 Security Notes

- **Change Default Password**: Immediately change the admin password after first login
- **SSL Certificate**: Consider adding SSL with Let's Encrypt
- **Firewall**: The script configures UFW - review rules with `ufw status`
- **Updates**: Regularly update the panel and system packages

## 🐛 Troubleshooting

### Common Issues

1. **Installation fails**: Check internet connection and try again
2. **Ports blocked**: Ensure ports 80, 443, 3000, 3001 are open
3. **Docker issues**: Restart Docker service: `sudo systemctl restart docker`
4. **Permission denied**: Ensure you're running with `sudo`

### Getting Help

If you encounter issues:
1. Check installation logs
2. Review system requirements
3. Ensure all dependencies are met
4. Contact support with error messages

## 🔄 Updating

To update Hype Panel:
```bash
cd /opt/hype-panel
git pull
docker-compose down
docker-compose up --build -d
```

## 📊 System Monitoring

Monitor your installation:
```bash
# Check service status
docker-compose ps

# View resource usage
docker stats

# Check system resources
htop
df -h
```

---
**Note**: This script is designed for fresh installations. For upgrades or custom configurations, manual installation is recommended.