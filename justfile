export COMPOSE_FILE := "docker-compose.local.yml"

# Default command to list all available commands.
default:
    @just --list

# build: Build python image.
build *args:
    @echo "Building python image..."
    @docker compose build {{args}}

# up: Start up containers.
up:
    @echo "Starting up containers..."
    @docker compose up -d --remove-orphans

# down: Stop containers.
down:
    @echo "Stopping containers..."
    @docker compose down

# prune: Remove containers and their volumes.
prune *args:
    @echo "Killing containers and removing volumes..."
    @docker compose down -v {{args}}

# logs: View container logs
logs *args:
    @docker compose logs -f {{args}}

# manage: Executes `manage.py` command.
manage +args:
    @docker compose run --rm django python ./manage.py {{args}}

# pytest: Run tests with pytest.
pytest *args:
    @docker compose run --rm django pytest {{args}}

# lint: Run linters and formatters, fixing what they can.
lint:
    uv run --only-group dev ruff check --fix
    uv run --only-group dev ruff format
    -uv run --only-group dev pyproject-fmt pyproject.toml
    -uv run --only-group dev djlint rats/templates --reformat
    uv run --only-group dev djlint rats/templates --lint
    node_modules/.bin/prettier --write .

# preflight: Boot the production image against Postgres and run migrations and deploy checks.
preflight *args:
    #!/usr/bin/env bash
    set -euo pipefail
    export COMPOSE_FILE=docker-compose.preflight.yml COMPOSE_PROJECT_NAME=rats-preflight
    trap 'docker compose down -v' EXIT
    docker compose up -d --wait --wait-timeout 120 {{args}} || { docker compose logs django; exit 1; }
    curl -sS --fail --retry 30 --retry-all-errors --retry-delay 1 --max-time 2 -o /dev/null \
        "http://$(docker compose port django 5000)/healthz/" || { docker compose logs django; exit 1; }
    docker compose exec -T django python manage.py migrate --noinput
    docker compose exec -T django python manage.py check --deploy --fail-level WARNING
