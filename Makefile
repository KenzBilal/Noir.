SHELL := /bin/bash
COMPOSE := $(shell if command -v docker-compose >/dev/null 2>&1; then echo docker-compose; else echo "docker compose"; fi)

.PHONY: up down logs-api migrate seed test

up:
	$(COMPOSE) up -d --build

down:
	$(COMPOSE) down

logs-api:
	$(COMPOSE) logs -f api

migrate:
	$(COMPOSE) exec api alembic upgrade head

seed:
	$(COMPOSE) exec api python scripts/seed_data.py

test:
	$(COMPOSE) exec api pytest -q
