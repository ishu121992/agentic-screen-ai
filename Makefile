# ==============================================================================
# Installation & Setup
# ==============================================================================

# Install dependencies using uv package manager
install:
	@where uv >nul 2>nul || (echo uv is not installed. Please install from https://astral.sh/uv && exit /b 1)
	uv sync --dev

# ==============================================================================
# Playground Targets
# ==============================================================================

# Launch local dev playground
playground:
	@echo ===============================================================================
	@echo ^| Starting your agent playground...
	@echo ^|
	@echo ^| Try asking: What's the weather in San Francisco?
	@echo ^|
	@echo ^| IMPORTANT: Select the 'app' folder to interact with your agent.
	@echo ===============================================================================
	uv run adk web . --port 8501 --reload_agents

# ==============================================================================
# Backend Deployment Targets
# ==============================================================================

# Deploy the agent remotely
backend:
	uv export --no-hashes --no-header --no-dev --no-emit-project --no-annotate > .requirements.txt 2>nul || uv export --no-hashes --no-header --no-dev --no-emit-project > .requirements.txt
	uv run app/agent_engine_app.py


# ==============================================================================
# Infrastructure Setup
# ==============================================================================

# Set up development environment resources using Terraform
setup-dev-env:
	@for /f "delims=" %%i in ('gcloud config get-value project') do set PROJECT_ID=%%i && cd deployment\terraform\dev && terraform init && terraform apply --var-file vars\env.tfvars --var dev_project_id=%PROJECT_ID% --auto-approve

# ==============================================================================
# Testing & Code Quality
# ==============================================================================

# Run unit and integration tests
test:
	uv run pytest tests/unit
	uv run pytest tests/integration

# Run code quality checks (codespell, ruff, mypy)
lint:
	uv sync --dev --extra lint
	uv run codespell
	uv run ruff check . --diff
	uv run ruff format . --check --diff
	uv run mypy .