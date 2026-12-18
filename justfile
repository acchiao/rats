export COMPOSE_FILE := "docker-compose.local.yml"

# List all available commands.
default:
    @just --list

# Build local images.
build *args:
    @docker compose build {{args}}

# Start up containers.
up:
    @docker compose up -d --remove-orphans

# Stop containers.
down:
    @docker compose down

# Remove containers and their volumes.
prune *args:
    @docker compose down -v {{args}}

# View container logs.
logs *args:
    @docker compose logs -f {{args}}

# Execute a `manage.py` command.
manage +args:
    @docker compose run --rm django python ./manage.py {{args}}

# Run tests with pytest.
pytest *args:
    @docker compose run --rm django pytest {{args}}

# Run linters and formatters, fixing what they can.
lint:
    uv run --only-group dev ruff check --fix
    uv run --only-group dev ruff format
    uv run --only-group dev pyproject-fmt pyproject.toml || [ $? -eq 1 ]
    uv run --only-group dev djlint rats/templates --reformat --warn
    uv run --only-group dev djlint rats/templates --lint
    docker run --rm --user "$(id -u):$(id -g)" -v "$PWD:/w" -w /w jnorwood/helm-docs:v1.16.1@sha256:2a582075b544e7cd3aa4d8aed78d3bd206b2e547ec5cb9c66ffb4cbde75f0525 --chart-search-root charts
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
    # kombu imports its redis transport lazily, so nothing above loads it
    docker compose exec -T django python -c "import kombu.transport.redis"
