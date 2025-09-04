# Zero-Touch DBT Models Makefile

.DEFAULT_GOAL := help

# Colors for output
BLUE := \033[36m
GREEN := \033[32m
YELLOW := \033[33m
RED := \033[31m
NC := \033[0m # No Color

## Help
help: ## Show this help message
	@echo "$(BLUE)Zero-Touch DBT Models - Available Commands$(NC)"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "$(GREEN)%-20s$(NC) %s\n", $$1, $$2}'

## Setup Commands
install: ## Install Python dependencies
	@echo "$(BLUE)Installing Python dependencies...$(NC)"
	pip install -r requirements.txt

setup: install ## Complete project setup
	@echo "$(BLUE)Setting up dbt project...$(NC)"
	dbt deps
	@echo "$(GREEN)Setup complete! Next steps:$(NC)"
	@echo "1. Configure your Snowflake connection in profiles.yml"
	@echo "2. Run 'make test-connection' to verify setup"
	@echo "3. Run 'make seed' to load sample data"

test-connection: ## Test Snowflake connection
	@echo "$(BLUE)Testing dbt connection...$(NC)"
	dbt debug

## Data Commands
seed: ## Load sample data into Snowflake
	@echo "$(BLUE)Loading sample data...$(NC)"
	dbt seed

compile: ## Compile dbt models
	@echo "$(BLUE)Compiling dbt models...$(NC)"
	dbt compile

run: ## Run all dbt models
	@echo "$(BLUE)Running all dbt models...$(NC)"
	dbt run

run-staging: ## Run only staging models
	@echo "$(BLUE)Running staging models...$(NC)"
	dbt run --select staging

run-marts: ## Run only mart models
	@echo "$(BLUE)Running mart models...$(NC)"
	dbt run --select marts

## Testing Commands
test: ## Run all dbt tests
	@echo "$(BLUE)Running dbt tests...$(NC)"
	dbt test

test-staging: ## Test staging models
	@echo "$(BLUE)Testing staging models...$(NC)"
	dbt test --select staging

test-marts: ## Test mart models
	@echo "$(BLUE)Testing mart models...$(NC)"
	dbt test --select marts

## Analysis Commands
analyze: ## Run analysis queries
	@echo "$(BLUE)Running analysis queries...$(NC)"
	dbt run --select analyses

schema-report: ## Generate schema change report
	@echo "$(BLUE)Generating schema change report...$(NC)"
	dbt run --select analyses.schema_change_impact_report

## Documentation Commands
docs: ## Generate and serve dbt documentation
	@echo "$(BLUE)Generating dbt documentation...$(NC)"
	dbt docs generate
	@echo "$(GREEN)Starting documentation server...$(NC)"
	dbt docs serve

## Cleanup Commands
clean: ## Clean dbt artifacts
	@echo "$(BLUE)Cleaning dbt artifacts...$(NC)"
	dbt clean

clean-all: clean ## Clean all generated files
	@echo "$(BLUE)Cleaning all generated files...$(NC)"
	rm -rf target/
	rm -rf dbt_packages/
	rm -rf logs/

## Development Commands
fresh-start: clean-all install setup seed ## Complete fresh start
	@echo "$(GREEN)Fresh start complete!$(NC)"

full-run: compile run test docs ## Complete pipeline run
	@echo "$(GREEN)Full pipeline run complete!$(NC)"

## Deployment Commands
deploy-dev: ## Deploy to development environment
	@echo "$(BLUE)Deploying to development...$(NC)"
	dbt run --target dev

deploy-prod: ## Deploy to production environment
	@echo "$(BLUE)Deploying to production...$(NC)"
	dbt run --target prod

## Monitoring Commands
check-schemas: ## Check for schema changes
	@echo "$(BLUE)Checking for schema changes...$(NC)"
	@echo "Connect to Snowflake and run:"
	@echo "CALL detect_schema_changes('RAW_DATA', 'CUSTOMERS');"

view-schema-log: ## View schema change log
	@echo "$(BLUE)Schema change log query:$(NC)"
	@echo "SELECT * FROM schema_changes_log ORDER BY tracked_at DESC LIMIT 20;"

## Utility Commands
lint: ## Run SQL linting (requires sqlfluff)
	@echo "$(BLUE)Running SQL linting...$(NC)"
	@command -v sqlfluff >/dev/null 2>&1 || { echo "$(RED)sqlfluff not installed. Run: pip install sqlfluff$(NC)"; exit 1; }
	sqlfluff lint models/

format: ## Format SQL files (requires sqlfluff)
	@echo "$(BLUE)Formatting SQL files...$(NC)"
	@command -v sqlfluff >/dev/null 2>&1 || { echo "$(RED)sqlfluff not installed. Run: pip install sqlfluff$(NC)"; exit 1; }
	sqlfluff fix models/

version: ## Show dbt version
	@echo "$(BLUE)dbt version:$(NC)"
	dbt --version

.PHONY: help install setup test-connection seed compile run run-staging run-marts test test-staging test-marts analyze schema-report docs clean clean-all fresh-start full-run deploy-dev deploy-prod check-schemas view-schema-log lint format version
