FROM ghcr.io/astral-sh/uv:0.13.15 AS uv

FROM python:3.14-slim-bookworm AS python-build-stage

COPY --from=uv /uv /uvx /bin/

ARG APP_HOME=/app

WORKDIR ${APP_HOME}

ENV UV_COMPILE_BYTECODE=1 UV_LINK_MODE=copy UV_PYTHON_DOWNLOADS=0 UV_PROJECT_ENVIRONMENT=/opt/venv

RUN apt-get update && apt-get install --no-install-recommends -y \
  build-essential \
  libpq-dev \
  wait-for-it \
  sudo git bash-completion nano ssh \
  && rm -rf /var/lib/apt/lists/*

RUN groupadd --gid 1000 dev-user \
  && useradd --uid 1000 --gid dev-user --shell /bin/bash --create-home dev-user \
  && echo dev-user ALL=\(root\) NOPASSWD:ALL > /etc/sudoers.d/dev-user \
  && chmod 0440 /etc/sudoers.d/dev-user

RUN --mount=type=cache,target=/root/.cache/uv \
    --mount=type=bind,source=pyproject.toml,target=pyproject.toml \
    --mount=type=bind,source=uv.lock,target=uv.lock \
    uv sync --locked --no-install-project

# no COPY of the source: compose and the devcontainer bind-mount it at /app

ENV PATH="${UV_PROJECT_ENVIRONMENT}/bin:$PATH"
ENV PYTHONPATH="${UV_PROJECT_ENVIRONMENT}/lib/python3.14/site-packages:$PYTHONPATH"

COPY --chmod=755 ./compose/production/django/entrypoint /entrypoint
COPY --chmod=755 ./compose/local/django/start /start
COPY --chmod=755 ./compose/local/django/celery/worker/start /start-celeryworker
COPY --chmod=755 ./compose/local/django/celery/beat/start /start-celerybeat
COPY --chmod=755 ./compose/local/django/celery/flower/start /start-flower


ENTRYPOINT ["/entrypoint"]
