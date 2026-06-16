# Production Deployment Guide

## Prerequisites
- Docker and Docker Compose installed
- Node.js 18+ (for local development)
- Git repository set up
- SSL certificates (for HTTPS)

## Step 1: Environment Setup

### Create production .env file
```bash
cp .env.example .env.production
```

Edit `.env.production` with your production values:
```env
NODE_ENV=production
PORT=5000
ALLOWED_ORIGINS=https://yourdomain.com,https://api.yourdomain.com

# Use managed database services (MongoDB Atlas, AWS RDS)
MONGO_URI=mongodb+srv://username:password@cluster.mongodb.net/api_monitoring
PG_HOST=prod-postgres.example.com
PG_PORT=5432
PG_DATABASE=api_monitoring
PG_USER=api_user
PG_PASSWORD=secure_password_here

# RabbitMQ should be a managed service or dedicated server
RABBITMQ_URL=amqp://user:password@rabbitmq.example.com:5672

# IMPORTANT: Generate a strong, random JWT secret
JWT_SECRET=$(openssl rand -base64 32)

# API rates and limits
RATE_LIMIT_WINDOW_MS=900000
RATE_LIMIT_MAX_REQUESTS=1000

# Other settings
LOG_LEVEL=info
VITE_API_BASE_URL=https://yourdomain.com/api
```

## Step 2: Database Setup

### MongoDB (Atlas recommended)
1. Create a MongoDB Atlas cluster
2. Enable authentication
3. Set network access whitelist
4. Get connection string
5. Update `MONGO_URI` in .env.production

### PostgreSQL (AWS RDS or DigitalOcean recommended)
1. Create managed PostgreSQL instance
2. Configure security groups/firewall
3. Run initialization script:
```bash
psql -h your-postgres-host -U admin -d postgres < server/scripts/init-postgres.sql
```

### RabbitMQ
- Use CloudAMQP (managed) or set up dedicated server
- Enable management plugin for monitoring
- Create separate queues/exchanges for different environments

## Step 3: Build Docker Images

```bash
# Build server image
docker build -f server/Dockerfile.prod -t your-registry/api-monitor-server:1.0.0 ./server

# Build frontend image
docker build -f dashboard/Dockerfile.prod -t your-registry/api-monitor-dashboard:1.0.0 ./dashboard

# Push to registry
docker push your-registry/api-monitor-server:1.0.0
docker push your-registry/api-monitor-dashboard:1.0.0
```

## Step 4: Deployment Options

### Option A: Docker Compose (Single Server)
```bash
docker-compose -f docker-compose.prod.yml \
  --env-file .env.production \
  up -d
```

### Option B: Kubernetes (Recommended for Scale)
```bash
# Create configmap and secrets
kubectl create configmap api-monitor-config --from-env-file=.env.production
kubectl create secret generic api-monitor-secrets --from-literal=JWT_SECRET=$(openssl rand -base64 32)

# Deploy using Helm or kubectl
kubectl apply -f k8s/deployment.yaml
```

### Option C: Cloud Platforms
- **AWS ECS/Fargate**: Use task definitions with ECR images
- **DigitalOcean App Platform**: Push Docker images, configure environment
- **Heroku**: Use buildpacks or Docker images
- **Railway/Render**: Connect Git repo for auto-deployment

## Step 5: SSL/HTTPS Setup

### Using Let's Encrypt with Certbot
```bash
certbot certonly --standalone -d yourdomain.com -d api.yourdomain.com
```

### Using in Nginx
```nginx
listen 443 ssl http2;
ssl_certificate /etc/letsencrypt/live/yourdomain.com/fullchain.pem;
ssl_certificate_key /etc/letsencrypt/live/yourdomain.com/privkey.pem;
ssl_protocols TLSv1.2 TLSv1.3;
ssl_ciphers HIGH:!aNULL:!MD5;
```

## Step 6: Reverse Proxy / Load Balancer

### Using Nginx as Reverse Proxy
```nginx
upstream api_backend {
    server localhost:5000;
}

server {
    listen 80;
    server_name yourdomain.com api.yourdomain.com;
    return 301 https://$server_name$request_uri;
}

server {
    listen 443 ssl http2;
    server_name yourdomain.com api.yourdomain.com;
    
    # SSL config here...
    
    location / {
        proxy_pass http://api_backend;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

## Step 7: Monitoring & Logging

### Application Monitoring
- **Sentry**: Error tracking
  ```javascript
  import * as Sentry from "@sentry/node";
  Sentry.init({ dsn: process.env.SENTRY_DSN });
  ```

- **DataDog**: APM and metrics
- **New Relic**: Full observability

### Centralized Logging
- **ELK Stack**: Elasticsearch, Logstash, Kibana
- **Splunk**: Enterprise logging
- **CloudWatch**: AWS native logging

### Alerting
- Set up alerts for:
  - Error rates > threshold
  - Response time > threshold
  - Server health checks failing
  - Disk space running low
  - Database connection failures

## Step 8: Backup & Recovery

### Database Backups
```bash
# MongoDB automated backup
mongodump --uri="mongodb+srv://..." --archive=backup.archive

# PostgreSQL backup
pg_dump postgresql://user:password@host/db > backup.sql

# Schedule with cron
0 2 * * * /backup-script.sh
```

### Disaster Recovery Plan
1. Document all critical configurations
2. Test backup restoration monthly
3. Keep backups in geographically distributed locations
4. Document recovery time objectives (RTO) and recovery point objectives (RPO)

## Step 9: Security Hardening

### Checklist
- [ ] Enable HTTPS everywhere
- [ ] Set security headers (CSP, HSTS, etc.)
- [ ] Rotate JWT secrets regularly
- [ ] Implement rate limiting
- [ ] Add request validation
- [ ] Use secrets management (HashiCorp Vault, AWS Secrets Manager)
- [ ] Enable database encryption at rest
- [ ] Set up IP whitelisting if needed
- [ ] Regular security audits
- [ ] Implement WAF (Web Application Firewall)

## Step 10: Performance Optimization

### Frontend
- [x] Minify and bundle using Vite
- [x] Enable gzip compression
- [x] Cache static assets (1 year)
- [ ] Use CDN for static files
- [ ] Implement lazy loading

### Backend
- [ ] Use Redis for caching
- [ ] Database query optimization and indexing
- [ ] Connection pooling
- [ ] Implement pagination
- [ ] API response compression

### Infrastructure
- [ ] Load balancing
- [ ] Horizontal scaling
- [ ] Auto-scaling based on metrics
- [ ] Database read replicas

## Step 11: CI/CD Pipeline

### GitHub Actions Example
```yaml
name: Deploy to Production

on:
  push:
    branches: [ main ]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      - name: Build and push Docker images
        run: |
          docker build -t registry/app:${{ github.sha }} .
          docker push registry/app:${{ github.sha }}
      - name: Deploy to production
        run: |
          # Deploy command here
```

## Step 12: Maintenance

### Regular Tasks
- [ ] Update dependencies monthly
- [ ] Review logs daily
- [ ] Monitor disk usage weekly
- [ ] Test backup restoration monthly
- [ ] Security patching as needed
- [ ] Performance reviews quarterly

### Troubleshooting
- Check logs: `docker logs container-name`
- Monitor resources: `docker stats`
- Inspect network: `docker network inspect api-monitor-network`
- Health checks: `curl http://localhost:5000/health`

## Rollback Procedure

```bash
# If deployment fails, rollback to previous version
docker-compose -f docker-compose.prod.yml down
git checkout previous-tag
docker-compose -f docker-compose.prod.yml up -d
```

## Support & Documentation

- API Docs: `/api/docs` (Swagger)
- System Health: `/health`
- Metrics: Prometheus endpoint (if configured)
- Logs: Centralized logging system

---

**Emergency Contacts:**
- On-call: [phone/email]
- Escalation: [phone/email]

**Documentation Links:**
- Architecture: See ARCHITECTURE.md
- API: See API_DOCS.md
- Troubleshooting: See TROUBLESHOOTING.md
