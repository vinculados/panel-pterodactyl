# Hype Panel - Development Quick Start Guide

## 🚀 Getting Started

### Prerequisites
- Node.js 18+ 
- Docker & Docker Compose
- Git

### Quick Setup

1. **Clone the repository:**
```bash
git clone https://github.com/yourusername/hype-panel.git
cd hype-panel
```

2. **Install dependencies:**
```bash
npm install
cd backend && npm install
cd ../frontend && npm install
```

3. **Start development environment:**
```bash
# In project root
docker-compose up -d
npm run dev
```

4. **Access the application:**
- Frontend: http://localhost:3000
- Backend API: http://localhost:3001
- Database: localhost:5432
- Redis: localhost:6379

## 🏗️ Project Structure

```
hype-panel/
├── backend/           # Node.js API server
│   ├── src/
│   │   ├── controllers/  # Request handlers
│   │   ├── models/       # Data models
│   │   ├── routes/       # API routes
│   │   ├── middleware/   # Custom middleware
│   │   └── utils/        # Helper functions
│   └── prisma/           # Database schema
├── frontend/          # React dashboard
│   ├── src/
│   │   ├── components/   # Reusable components
│   │   ├── pages/        # Page components
│   │   ├── hooks/        # Custom hooks
│   │   └── stores/       # State management
├── docker/            # Docker configurations
├── installer/         # Installation scripts
└── docs/              # Documentation
```

## 🔧 Development Commands

### Backend
```bash
cd backend
npm run dev        # Start development server
npm run build      # Build for production
npm run test       # Run tests
npm run lint       # Lint code
```

### Frontend
```bash
cd frontend
npm run dev        # Start development server
npm run build      # Build for production
npm run test       # Run tests
npm run lint       # Lint code
```

### Full Stack
```bash
# From project root
npm run dev        # Start both frontend and backend
npm run build      # Build both applications
docker-compose up  # Start with Docker
```

## 🗄️ Database Setup

1. **Start database containers:**
```bash
docker-compose up -d postgres redis
```

2. **Run database migrations:**
```bash
cd backend
npx prisma migrate dev
npx prisma generate
```

3. **Seed database (optional):**
```bash
npx prisma db seed
```

## 🔐 Environment Variables

Copy `.env.example` to `.env` in both backend and frontend directories and configure:

**Backend (.env):**
```env
DATABASE_URL=postgresql://postgres:password@localhost:5432/hype_panel
REDIS_URL=redis://localhost:6379
JWT_SECRET=your-jwt-secret
PORT=3001
```

## 🐛 Troubleshooting

### Common Issues

1. **Port already in use:**
   - Change ports in `docker-compose.yml` and `.env` files

2. **Database connection failed:**
   - Ensure Docker containers are running
   - Check database credentials in `.env`

3. **Dependency installation errors:**
   - Clear npm cache: `npm cache clean --force`
   - Delete `node_modules` and reinstall

### Useful Commands

```bash
# View logs
docker-compose logs

# Stop all services
docker-compose down

# Rebuild containers
docker-compose up --build

# Reset database
docker-compose down -v
docker-compose up -d
```

## 🤝 Contributing

1. Fork the repository
2. Create feature branch (`git checkout -b feature/amazing-feature`)
3. Commit changes (`git commit -m 'Add amazing feature'`)
4. Push to branch (`git push origin feature/amazing-feature`)
5. Open Pull Request

## 📚 Additional Resources

- [API Documentation](./api.md)
- [Frontend Components Guide](./frontend-components.md)
- [Database Schema](./database-schema.md)
- [Deployment Guide](./deployment.md)