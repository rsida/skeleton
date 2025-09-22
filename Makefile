DOCKER_COMPOSE = docker compose
PHP_CONTAINER = php

.DEFAULT_GOAL := help
.PHONY: help requirements init rebuild up down restart logs bash-php bash-php-root console composer exec cc fix-perms \
		trust-ca mail-test

help:
	@echo "📋 Available commands:"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-20s\033[0m %s\n", $$1, $$2}'

requirements: ## Install requirements
	@echo "📦 Install requirements..."
	bash docker/install-requirements.sh

rebuild: ## Rebuild image and start containers
	@echo "🔨 Rebuild image and start containers..."
	$(DOCKER_COMPOSE) down --volumes --remove-orphans
	$(DOCKER_COMPOSE) build --no-cache
	$(DOCKER_COMPOSE) up -d

init: ## Full reset of the environment (images + volumes + orphans)
	@echo "♻️ Full reset of the environment (images + volumes + orphans)..."
	$(DOCKER_COMPOSE) down --volumes --remove-orphans
	$(DOCKER_COMPOSE) build --no-cache
	$(DOCKER_COMPOSE) up -d

up: ## Start containers
	@echo "🚀 Start containers..."
	$(DOCKER_COMPOSE) up -d

down: ## Stop containers
	@echo "🛑 Stop containers..."
	$(DOCKER_COMPOSE) down

restart: ## Restart containers
	down
	up

logs: ## Display logs
	$(DOCKER_COMPOSE) logs -f

bash-php: ## Open PHP shell with basic user
	@echo "💻 Open PHP shell with basic user..."
	$(DOCKER_COMPOSE) exec $(PHP_CONTAINER) bash

bash-php-root: ## Open PHP shell with root user
	@echo "🧑‍💻 Open PHP shell with root user..."
	$(DOCKER_COMPOSE) exec --user root $(PHP_CONTAINER) bash

console: ## Execute bin/console from Symfony
	@echo "⚡ Execute bin/console from Symfony : $(ARGS)"
	$(DOCKER_COMPOSE) exec $(PHP_CONTAINER) php bin/console $(ARGS)

composer: ## Execute Composer from PHP container
	@echo "📦 Execute Composer from PHP container : $(ARGS)"
	$(DOCKER_COMPOSE) exec $(PHP_CONTAINER) composer $(ARGS)

exec: ## Execute a command from PHP container
	@echo "📡 Execute a command from PHP container : $(CMD)"
	$(DOCKER_COMPOSE) exec $(PHP_CONTAINER) $(CMD)

cc: ## Clearing Symfony cache
	@echo "🧹 Clearing Symfony cache..."
	$(DOCKER_COMPOSE) exec $(PHP_CONTAINER) php bin/console cache:clear

fix-perms: ## Fixing permissions for var/
	@echo "🔑 Fixing permissions for var/"
	$(DOCKER_COMPOSE) exec --user root $(PHP_CONTAINER) chown -R www-data:www-data var
	$(DOCKER_COMPOSE) exec --user root $(PHP_CONTAINER) chmod -R 775 var

trust-ca: ## Exporting mkcert Root CA to Windows Desktop
	@echo "🔑 Exporting mkcert Root CA to Windows Desktop..."
	$(eval CAROOT := $(shell mkcert -CAROOT))
	@if [ -f "$(CAROOT)/rootCA.pem" ]; then \
		cp "$(CAROOT)/rootCA.pem" /mnt/c/Users/$$(/mnt/c/Windows/System32/whoami.exe | cut -d\\ -f2)/Desktop/mkcert-rootCA.pem; \
		echo "✅ mkcert root CA copied to your Windows Desktop."; \
		echo "📌 To install it:"; \
		echo "  1) Open 'certmgr.msc' (press Win+R, type certmgr.msc, Enter)"; \
		echo "  2) Go to 'Trusted Root Certification Authorities' > Certificates"; \
		echo "  3) Right-click > All Tasks > Import"; \
		echo "  4) Select mkcert-rootCA.pem from your Desktop and finish the wizard."; \
		echo "🔁 Then restart your browser."; \
	else \
		echo "❌ No mkcert root CA found. Run 'mkcert -install' first."; \
	fi

mail-test: ## Sending test mail
	@echo "✉️ Sending test mail..."
	$(DOCKER_COMPOSE) exec $(PHP_CONTAINER) php bin/console mailer:test --from=from@example.com --body=Hello to@example.com

xdebug-on: ## Restart PHP container with Xdebug enabled
	@echo "🪲 Enabling Xdebug..."
	XDEBUG_MODE=debug $(DOCKER_COMPOSE) up -d php

xdebug-off: ## Restart PHP container with Xdebug disabled
	@echo "🚀 Disabling Xdebug..."
	XDEBUG_MODE=off $(DOCKER_COMPOSE) up -d php
