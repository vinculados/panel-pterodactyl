# Hype Panel

A modern, professional Minecraft server management panel inspired by Pterodactyl, built with cutting-edge technologies for optimal performance and user experience.

## 🎯 Features

- **Real-time Console**: Live Minecraft server console with WebSocket connectivity
- **Intuitive Dashboard**: Modern UI with comprehensive server metrics (CPU, RAM, Storage, Players, TPS)
- **Server Management**: Start, stop, restart, reinstall Minecraft servers
- **File Management**: Upload, download, edit files with permission controls
- **Admin Panel**: Complete administrative interface for users, plans, nodes, and servers
- **Authentication**: Secure JWT-based auth with role-based access control
- **Multi-node Support**: Manage servers across multiple physical/virtual machines
- **Audit Logging**: Complete action logging and audit trails

## 🛠️ Tech Stack

### Backend
- **Node.js** with Express.js
- **Socket.IO** for real-time communication
- **PostgreSQL** database with Prisma ORM
- **Redis** for caching and session management
- **JWT** for authentication

### Frontend
- **React** with TypeScript
- **TailwindCSS** for styling
- **Chart.js** for metrics visualization
- **Socket.IO Client** for real-time updates

### Infrastructure
- **Docker** containerization support
- **Debian/Ubuntu** LTS compatibility
- **GitHub Codespaces** ready development environment

## 🚀 Quick Start

### Development Setup

```bash
# Clone the repository
git clone https://github.com/yourusername/hype-panel.git
cd hype-panel

# Install dependencies
npm install

# Start development environment
docker-compose up -d
npm run dev
```

### Production Installation

```bash
# Download and run installation script
curl -fsSL https://raw.githubusercontent.com/yourusername/hype-panel/main/install.sh | bash
```

## 📁 Project Structure

```
hype-panel/
├── backend/           # Node.js API server
├── frontend/          # React dashboard
├── installer/         # Installation scripts
├── docker/            # Docker configurations
├── docs/              # Documentation
├── tests/             # Test suites
└── scripts/           # Utility scripts
```

## 🔧 Requirements

- **OS**: Debian 10+/Ubuntu 18.04+ LTS
- **RAM**: Minimum 2GB (4GB recommended)
- **Storage**: Minimum 20GB SSD
- **Node.js**: Version 18+
- **Database**: PostgreSQL 13+

## 🤝 Contributing

Contributions are welcome! Please read our [Contributing Guide](docs/CONTRIBUTING.md) for details.

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 💬 Community

Join our Discord community for support and discussions!

---

**Note**: This is an early development version. Features and APIs may change before stable release.