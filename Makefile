.PHONY: help build build-prod up down logs health test backup restore security-check performance-test

help:
	@echo "API Monitoring System - Production Commands"
	@echo ""
	@echo "Setup:"
	@echo "  make setup              - Initial setup and dependencies"
	@echo "  make env-prod          - Create production environment"
	@echo ""
	@echo "Docker:"
	@echo "  make build             - Build Docker images"
	@echo "  make build-prod        - Build production Docker images"
	@echo "  make up                - Start all services (docker-compose)"
	@echo "  make down              - Stop all services"
	@echo "  make logs              - View service logs"
	@echo "  make logs-follow       - Follow service logs"
	@echo ""
	@echo "Monitoring:"
	@echo "  make health            - Check service health"
	@echo "  make ps                - Show running containers"
	@echo "  make stats             - Show container resource usage"
	@echo ""
	@echo "Maintenance:"
	@echo "  make backup            - Backup databases"
	@echo "  make restore           - Restore from backup"
	@echo "  make migrate           - Run database migrations"
	@echo "  make clean             - Clean up unused images/volumes"
	@echo ""
	@echo "Testing:"
	@echo "  make test              - Run tests"
	@echo "  make security-check    - Run security audit"
	@echo "  make performance-test  - Run performance test"
	@echo ""
	@echo "Deployment:"
	@echo "  make deploy-prod       - Deploy to production"
	@echo "  make rollback          - Rollback to previous version"
	@echo "  make restart           - Restart all services"

setup:
	@echo "Installing dependencies..."
	cd server && npm install
	cd dashboard && npm install
	@echo "Setup complete!"

env-prod:
	@echo "Creating production environment..."
	@if [ ! -f .env.production ]; then \
		cp .env.example .env.production; \
		echo "⚠️  .env.production created. Please update with your settings."; \
	else \
		echo "✓ .env.production already exists"; \
	fi

build:
	@echo "Building Docker images..."
	docker build -f server/Dockerfile -t api-monitor-server:dev ./server
	docker build -f dashboard/Dockerfile -t api-monitor-dashboard:dev ./dashboard
	@echo "✓ Images built successfully"

build-prod:
	@echo "Building production Docker images..."
	docker build -f server/Dockerfile.prod -t api-monitor-server:prod ./server
	docker build -f dashboard/Dockerfile.prod -t api-monitor-dashboard:prod ./dashboard
	@echo "✓ Production images built successfully"

up:
	@echo "Starting services..."
	docker-compose up -d
	@sleep 5
	@echo "✓ Services started"
	@echo "Access: http://localhost:3000"
	@echo "API: http://localhost:5000"

down:
	@echo "Stopping services..."
	docker-compose down
	@echo "✓ Services stopped"

logs:
	@docker-compose logs

logs-follow:
	@docker-compose logs -f

health:
	@echo "Checking service health..."
	@echo "Server: " && curl -s http://localhost:5000/health | jq . || echo "❌ Server not responding"
	@echo "Dashboard: " && curl -s http://localhost:3000 > /dev/null && echo "✓ Running" || echo "❌ Not responding"
	@echo ""
	@docker-compose ps

ps:
	@docker-compose ps

stats:
	@docker stats --no-stream

backup:
	@echo "Creating backups..."
	@mkdir -p ./backups
	@echo "Backing up MongoDB..."
	@docker exec api-monitor-mongo mongodump --archive=/backups/mongo-$$(date +%Y%m%d-%H%M%S).archive
	@echo "Backing up PostgreSQL..."
	@docker exec api-monitor-postgres pg_dump -U postgres api_monitoring | gzip > ./backups/pg-$$(date +%Y%m%d-%H%M%S).sql.gz
	@echo "✓ Backups created in ./backups/"
	@ls -lh ./backups/

restore:
	@echo "Available backups:"
	@ls -1 ./backups/ | grep -E "(mongo|pg)"
	@read -p "Enter backup file to restore: " FILE; \
	if [[ $$FILE == mongo-* ]]; then \
		docker exec -i api-monitor-mongo mongorestore --archive < ./backups/$$FILE; \
	elif [[ $$FILE == pg-* ]]; then \
		docker exec -i api-monitor-postgres gunzip -c ./backups/$$FILE | psql -U postgres; \
	fi

migrate:
	@echo "Running database migrations..."
	@docker exec api-monitor-server npm run migrate
	@echo "✓ Migrations complete"

clean:
	@echo "Cleaning up Docker resources..."
	@docker system prune -f --volumes
	@echo "✓ Cleanup complete"

test:
	@echo "Running tests..."
	@cd server && npm test
	@cd ../dashboard && npm test
	@echo "✓ Tests complete"

security-check:
	@echo "Running security audit..."
	@cd server && npm audit
	@cd ../dashboard && npm audit
	@echo "✓ Security audit complete"

performance-test:
	@echo "Running performance test..."
	@echo "Testing API response time..."
	@for i in {1..100}; do \
		curl -s -o /dev/null -w "Response time: %{time_total}s\n" http://localhost:5000/health; \
	done
	@echo "✓ Performance test complete"

deploy-prod:
	@echo "🚀 Deploying to production..."
	@if [ ! -f .env.production ]; then \
		echo "❌ .env.production not found. Run 'make env-prod' first."; \
		exit 1; \
	fi
	@echo "Building production images..."
	@make build-prod
	@echo "Stopping old services..."
	@docker-compose -f docker-compose.prod.yml down
	@echo "Starting new services..."
	@docker-compose -f docker-compose.prod.yml --env-file .env.production up -d
	@sleep 10
	@echo "Verifying deployment..."
	@make health
	@echo "✓ Deployment complete!"

rollback:
	@echo "Rolling back to previous version..."
	@git log --oneline -n 5
	@read -p "Enter commit hash to rollback to: " COMMIT; \
	git reset --hard $$COMMIT; \
	docker-compose down; \
	make build; \
	make up
	@echo "✓ Rollback complete"

restart:
	@echo "Restarting services..."
	@docker-compose restart
	@sleep 5
	@make health
	@echo "✓ Restart complete"

.DEFAULT_GOAL := help
