#!/bin/bash

# API Monitoring System - Production Deployment Script
# This script helps set up the application for production deployment

set -e

echo "🚀 API Monitoring System - Production Setup"
echo "==========================================="
echo ""

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check prerequisites
echo "📋 Checking prerequisites..."

# Check Docker
if ! command -v docker &> /dev/null; then
    echo -e "${RED}❌ Docker is not installed${NC}"
    echo "Install from: https://www.docker.com/products/docker-desktop"
    exit 1
fi
echo -e "${GREEN}✓ Docker installed${NC}"

# Check Docker Compose
if ! command -v docker-compose &> /dev/null; then
    echo -e "${RED}❌ Docker Compose is not installed${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Docker Compose installed${NC}"

# Check Git
if ! command -v git &> /dev/null; then
    echo -e "${RED}❌ Git is not installed${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Git installed${NC}"

echo ""
echo "🔧 Setup Configuration"
echo "===================="
echo ""

# Ask for environment
echo "Which environment are you setting up?"
select ENV in "development" "staging" "production"; do
    case $ENV in
        development )
            ENV_FILE=".env.development"
            COMPOSE_FILE="docker-compose.yml"
            break
            ;;
        staging )
            ENV_FILE=".env.staging"
            COMPOSE_FILE="docker-compose.prod.yml"
            break
            ;;
        production )
            ENV_FILE=".env.production"
            COMPOSE_FILE="docker-compose.prod.yml"
            break
            ;;
    esac
done

echo -e "${YELLOW}Setting up for: $ENV${NC}"
echo ""

# Create environment file if it doesn't exist
if [ ! -f "$ENV_FILE" ]; then
    echo "📝 Creating $ENV_FILE..."
    cp .env.example "$ENV_FILE"
    
    # Generate JWT secret
    JWT_SECRET=$(openssl rand -base64 32)
    sed -i "s|JWT_SECRET=.*|JWT_SECRET=$JWT_SECRET|" "$ENV_FILE"
    
    echo -e "${GREEN}✓ $ENV_FILE created${NC}"
    echo ""
    echo -e "${YELLOW}⚠️  Please edit $ENV_FILE with your settings:${NC}"
    echo "  - Database URLs"
    echo "  - RabbitMQ credentials"
    echo "  - Allowed origins (CORS)"
    echo "  - API base URL"
    echo ""
    read -p "Press Enter once you've updated $ENV_FILE..."
else
    echo -e "${GREEN}✓ $ENV_FILE already exists${NC}"
fi

echo ""
echo "🐳 Docker Setup"
echo "==============="
echo ""

# Build images
read -p "Build Docker images? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "🔨 Building Docker images..."
    
    if [ "$ENV" = "production" ] || [ "$ENV" = "staging" ]; then
        docker build -f server/Dockerfile.prod -t api-monitor-server:$ENV ./server
        docker build -f dashboard/Dockerfile.prod -t api-monitor-dashboard:$ENV ./dashboard
    else
        docker build -f server/Dockerfile -t api-monitor-server:$ENV ./server
        docker build -f dashboard/Dockerfile -t api-monitor-dashboard:$ENV ./dashboard
    fi
    
    echo -e "${GREEN}✓ Docker images built${NC}"
fi

echo ""
echo "🗄️  Database Setup"
echo "=================="
echo ""

read -p "Use external databases? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo -e "${YELLOW}External Database Mode${NC}"
    echo "You'll need to provide connection strings for:"
    echo "  - MongoDB Atlas: https://www.mongodb.com/cloud/atlas"
    echo "  - PostgreSQL: AWS RDS, DigitalOcean, or self-hosted"
    echo "  - RabbitMQ: CloudAMQP or self-hosted"
    echo ""
    read -p "Update your connection strings in $ENV_FILE"
else
    echo -e "${YELLOW}Using Docker services (included in compose file)${NC}"
    echo "Services: MongoDB, PostgreSQL, RabbitMQ"
fi

echo ""
echo "🚀 Starting Services"
echo "===================="
echo ""

read -p "Start services now? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "Starting services..."
    
    if [ "$ENV" = "production" ] || [ "$ENV" = "staging" ]; then
        docker-compose -f $COMPOSE_FILE --env-file $ENV_FILE up -d
    else
        docker-compose up -d
    fi
    
    echo ""
    echo "⏳ Waiting for services to start..."
    sleep 5
    
    # Health check
    echo ""
    echo "🏥 Health Check"
    echo "==============="
    
    if curl -s http://localhost:5000/health > /dev/null 2>&1; then
        echo -e "${GREEN}✓ API Server: Running${NC}"
    else
        echo -e "${RED}❌ API Server: Not responding${NC}"
    fi
    
    if curl -s http://localhost:3000 > /dev/null 2>&1; then
        echo -e "${GREEN}✓ Dashboard: Running${NC}"
    else
        echo -e "${RED}❌ Dashboard: Not responding${NC}"
    fi
fi

echo ""
echo "✅ Setup Complete!"
echo "=================="
echo ""
echo "Next steps:"
echo ""

if [ "$ENV" = "production" ]; then
    echo "1. Configure SSL/HTTPS (Nginx reverse proxy)"
    echo "2. Set up monitoring (Sentry, DataDog, etc.)"
    echo "3. Configure backups and disaster recovery"
    echo "4. Set up CI/CD pipeline (.github/workflows/ci-cd.yml)"
    echo "5. Create DNS records pointing to your server"
    echo "6. Test with: curl https://yourdomain.com"
elif [ "$ENV" = "staging" ]; then
    echo "1. Run tests: make test"
    echo "2. Monitor logs: docker-compose logs -f"
    echo "3. Access: http://localhost:3000"
    echo "4. API: http://localhost:5000"
else
    echo "1. Frontend: http://localhost:3000"
    echo "2. API: http://localhost:5000"
    echo "3. View logs: docker-compose logs -f"
    echo "4. Stop: docker-compose down"
fi

echo ""
echo "📚 Documentation:"
echo "  - Deployment: See DEPLOYMENT.md"
echo "  - Production: See PRODUCTION_READY.md"
echo "  - Commands: make help"
echo ""

# Offer to open browser for development
if [ "$ENV" = "development" ]; then
    read -p "Open browser now? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        if command -v xdg-open &> /dev/null; then
            xdg-open http://localhost:3000
        elif command -v open &> /dev/null; then
            open http://localhost:3000
        else
            echo "Visit http://localhost:3000 in your browser"
        fi
    fi
fi

echo ""
echo -e "${GREEN}🎉 All set! Happy monitoring!${NC}"
