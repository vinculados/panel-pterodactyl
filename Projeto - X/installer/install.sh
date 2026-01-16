#!/bin/bash

# Hype Panel Installation Script
# Compatible with Debian 10+/Ubuntu 18.04+ LTS

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logging function
log() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if running as root
check_root() {
    if [[ $EUID -ne 0 ]]; then
        error "This script must be run as root"
        exit 1
    fi
}

# Detect OS and version
detect_os() {
    if [ -f /etc/os-release ]; then
        . /etc/os-release
        OS=$NAME
        VERSION=$VERSION_ID
    else
        error "Cannot detect OS"
        exit 1
    fi
    
    log "Detected OS: $OS $VERSION"
}

# Update system packages
update_system() {
    log "Updating system packages..."
    apt update && apt upgrade -y
    success "System packages updated"
}

# Install required dependencies
install_dependencies() {
    log "Installing required dependencies..."
    
    # Install Node.js 18
    curl -fsSL https://deb.nodesource.com/setup_18.x | bash -
    apt-get install -y nodejs
    
    # Install Docker
    curl -fsSL https://get.docker.com -o get-docker.sh
    sh get-docker.sh
    
    # Install Docker Compose
    curl -L "https://github.com/docker/compose/releases/download/v2.20.2/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
    chmod +x /usr/local/bin/docker-compose
    
    # Install other dependencies
    apt-get install -y \
        git \
        curl \
        wget \
        unzip \
        ufw \
        fail2ban
    
    success "Dependencies installed"
}

# Configure firewall
configure_firewall() {
    log "Configuring firewall..."
    
    # Enable UFW
    ufw --force enable
    
    # Allow SSH (port 22)
    ufw allow ssh
    
    # Allow web interface (port 80, 443)
    ufw allow 80/tcp
    ufw allow 443/tcp
    
    # Allow Docker ports
    ufw allow 3000/tcp
    ufw allow 3001/tcp
    
    success "Firewall configured"
}

# Setup Hype Panel
setup_hype_panel() {
    log "Setting up Hype Panel..."
    
    # Create installation directory
    INSTALL_DIR="/opt/hype-panel"
    mkdir -p $INSTALL_DIR
    
    # Clone repository (or download release)
    if [ ! -d "$INSTALL_DIR/.git" ]; then
        git clone https://github.com/yourusername/hype-panel.git $INSTALL_DIR
    fi
    
    cd $INSTALL_DIR
    
    # Set proper permissions
    chown -R $(logname):$(logname) $INSTALL_DIR
    
    # Create environment files
    if [ ! -f "backend/.env" ]; then
        cp backend/.env.example backend/.env
        # Generate JWT secret
        sed -i "s/your-super-secret-jwt-key-here-change-in-production/$(openssl rand -hex 32)/" backend/.env
    fi
    
    success "Hype Panel setup completed"
}

# Start services
start_services() {
    log "Starting Hype Panel services..."
    
    cd $INSTALL_DIR
    
    # Build and start Docker containers
    docker-compose up -d
    
    # Wait for services to start
    sleep 30
    
    success "Services started successfully"
}

# Display completion message
show_completion() {
    echo ""
    echo "=================================="
    echo "   HYPE PANEL INSTALLATION COMPLETE"
    echo "=================================="
    echo ""
    echo "Web Interface: http://$(hostname -I | awk '{print $1}'):3000"
    echo "API Endpoint: http://$(hostname -I | awk '{print $1}'):3001"
    echo ""
    echo "Default Credentials:"
    echo "Username: admin@example.com"
    echo "Password: admin123"
    echo ""
    echo "Important files:"
    echo "- Configuration: $INSTALL_DIR/backend/.env"
    echo "- Logs: $INSTALL_DIR/logs/"
    echo "- Data: Docker volumes"
    echo ""
    echo "To manage services:"
    echo "  cd $INSTALL_DIR"
    echo "  docker-compose up -d          # Start services"
    echo "  docker-compose down           # Stop services"
    echo "  docker-compose logs           # View logs"
    echo ""
    success "Installation completed successfully!"
}

# Main installation function
main() {
    echo "=================================="
    echo "   HYPE PANEL INSTALLATION SCRIPT"
    echo "=================================="
    echo ""
    
    check_root
    detect_os
    update_system
    install_dependencies
    configure_firewall
    setup_hype_panel
    start_services
    show_completion
}

# Run main function
main "$@"