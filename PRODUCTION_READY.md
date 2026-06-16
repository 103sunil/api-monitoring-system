# Production Readiness Guide

## Quick Start for Production

### 1. Environment Configuration
```bash
# Copy and configure environment
cp .env.example .env.production

# Generate secure JWT secret
openssl rand -base64 32

# Set in .env.production
JWT_SECRET=your-generated-secret
```

### 2. Database Setup (Recommended Services)

#### MongoDB
- **Option 1: MongoDB Atlas** (Recommended)
  - Sign up at https://www.mongodb.com/cloud/atlas
  - Create cluster
  - Get connection string
  - Update MONGO_URI

- **Option 2: Self-hosted**
  - Docker: Use docker-compose.prod.yml
  - Enable authentication
  - Enable encryption at rest
  - Set up automatic backups

#### PostgreSQL
- **Option 1: AWS RDS** (Recommended)
  - Create instance
  - Configure security groups
  - Run migrations
  - Update PG_* variables

- **Option 2: DigitalOcean Managed Database**
  - Create cluster
  - Configure firewall
  - Update connection strings

- **Option 3: Self-hosted**
  - Use docker-compose.prod.yml
  - Set up replication
  - Configure backups

#### RabbitMQ
- **Option 1: CloudAMQP** (Recommended - Managed)
  - Sign up at cloudamqp.com
  - Create instance
  - Get AMQP URL
  - Update RABBITMQ_URL

- **Option 2: AWS RabbitMQ** 
  - Create broker
  - Configure security
  - Update credentials

- **Option 3: Self-hosted**
  - Use docker-compose.prod.yml
  - Enable management plugin
  - Set up clustering

### 3. Docker Deployment

```bash
# Build images
docker build -f server/Dockerfile.prod -t your-registry/api-server:v1.0.0 ./server
docker build -f dashboard/Dockerfile.prod -t your-registry/api-dashboard:v1.0.0 ./dashboard

# Push to registry
docker push your-registry/api-server:v1.0.0
docker push your-registry/api-dashboard:v1.0.0

# Deploy with compose
docker-compose -f docker-compose.prod.yml --env-file .env.production up -d

# Verify services
docker-compose -f docker-compose.prod.yml ps
docker-compose -f docker-compose.prod.yml logs -f server
```

### 4. SSL/HTTPS

```bash
# Generate self-signed cert (testing)
openssl req -x509 -newkey rsa:4096 -keyout key.pem -out cert.pem -days 365 -nodes

# Production: Use Let's Encrypt
certbot certonly --standalone -d yourdomain.com
```

### 5. Security Configuration

**Required Environment Variables:**
```env
NODE_ENV=production
JWT_SECRET=generated-secret-key
ALLOWED_ORIGINS=https://yourdomain.com
```

**Security Headers (Already in Nginx):**
- X-Content-Type-Options: nosniff
- X-Frame-Options: SAMEORIGIN
- X-XSS-Protection: 1; mode=block
- Content-Security-Policy: default-src 'self'
- HTTPS enforced (redirect 80→443)

**Database Security:**
- Encryption at rest enabled
- TLS for connections
- Regular backups
- Access control (IP whitelisting)

### 6. Monitoring Setup

**Health Check:**
```bash
curl http://localhost:5000/health
# Response: { "status": "healthy", "timestamp": "...", "uptime": ... }
```

**Logging:**
- All containers log to docker logs
- Configure centralized logging (ELK, Datadog, etc.)
- Log levels: error, warn, info, debug

**Metrics:**
- Container resource monitoring: `docker stats`
- Application performance: APM tool
- Database performance: Native tools

### 7. Scalability

**Horizontal Scaling:**
```bash
# Run multiple server instances
docker-compose -f docker-compose.prod.yml up -d --scale server=3

# Use load balancer (Nginx, HAProxy)
```

**Database Scaling:**
- Read replicas for analytics
- Sharding if needed
- Connection pooling (already configured)

**Message Queue Scaling:**
- RabbitMQ clustering
- Topic-based queues
- Consumer groups

### 8. Backup Strategy

**Daily Automated Backups:**
```bash
# MongoDB
mongodump --uri="$MONGO_URI" --archive=/backups/mongo-$(date +%Y%m%d).archive

# PostgreSQL
pg_dump "$POSTGRES_URI" | gzip > /backups/pg-$(date +%Y%m%d).sql.gz

# Schedule with cron (2 AM daily)
0 2 * * * /backup-script.sh
```

**Retention Policy:**
- Daily backups: 7 days
- Weekly backups: 4 weeks
- Monthly backups: 12 months
- Geo-redundant storage

### 9. Update & Rollback

**Rolling Update:**
```bash
# Build new version
docker build -f server/Dockerfile.prod -t api-server:v1.1.0 ./server

# Update compose file tag
# Recreate container
docker-compose -f docker-compose.prod.yml up -d --force-recreate server

# Verify
docker-compose -f docker-compose.prod.yml logs server
```

**Rollback (if needed):**
```bash
# Revert image tag to previous version
# Recreate container
docker-compose -f docker-compose.prod.yml up -d --force-recreate server
```

### 10. Troubleshooting

**Container won't start:**
```bash
docker-compose -f docker-compose.prod.yml logs server
# Check: Memory, disk space, permissions
```

**Database connection failing:**
```bash
# Test connection
mongo "mongodb+srv://user:pass@host/db"
psql postgresql://user:pass@host:5432/db

# Check: Firewall, credentials, network
```

**High memory usage:**
```bash
docker stats
# Increase container memory limit in docker-compose.prod.yml
```

**Slow API responses:**
```bash
# Check database query performance
# Enable query logging
# Add indexes if needed
```

## Critical Checklist Before Production

- [ ] HTTPS/SSL enabled
- [ ] Database backups working
- [ ] JWT_SECRET changed from default
- [ ] ALLOWED_ORIGINS configured
- [ ] Rate limiting tested
- [ ] Error handling verified
- [ ] Logging configured
- [ ] Monitoring alerts set up
- [ ] Database optimization done
- [ ] Performance tested (load test)
- [ ] Security audit completed
- [ ] Disaster recovery tested
- [ ] Team trained on deployment
- [ ] Documentation updated
- [ ] Runbook created for common issues

## Performance Targets

- API response time: < 200ms (p95)
- Dashboard load time: < 3s
- Database query time: < 100ms (p95)
- Error rate: < 0.1%
- Uptime: 99.9%+

## Support Resources

- **Documentation**: See DEPLOYMENT.md
- **Logs**: Docker logs, centralized logging system
- **Metrics**: Prometheus, Grafana
- **Alerting**: PagerDuty, Opsgenie
- **Scaling**: Auto-scaling groups, Kubernetes

---

**Version:** 1.0.0
**Last Updated:** 2026-06-16
**Maintainer:** DevOps Team
