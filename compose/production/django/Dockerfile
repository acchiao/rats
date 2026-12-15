FROM --platform=$BUILDPLATFORM docker.io/node:26.15-bookworm-slim AS client-builder

ARG APP_HOME=/app
WORKDIR ${APP_HOME}
COPY ./package.json ./package-lock.json ${APP_HOME}/
RUN npm ci
COPY ./webpack ${APP_HOME}/webpack
COPY ./rats/static ${APP_HOME}/rats/static
RUN npm run build
FROM ghcr.io/astral-sh/uv:0.13.15 AS uv

FROM python:3.14-slim-bookworm AS python-build-stage

COPY --from=uv /uv /bin/uv

ENV UV_COMPILE_BYTECODE=1 UV_LINK_MODE=copy UV_PYTHON_DOWNLOADS=0 UV_PROJECT_ENVIRONMENT=/opt/venv

ARG APP_HOME=/app

WORKDIR ${APP_HOME}

RUN apt-get update && apt-get install --no-install-recommends -y \
  build-essential \
  libpq-dev


RUN --mount=type=cache,target=/root/.cache/uv \
    --mount=type=bind,source=uv.lock,target=uv.lock \
    --mount=type=bind,source=pyproject.toml,target=pyproject.toml \
    uv sync --locked --no-install-project --no-dev
COPY . ${APP_HOME}
COPY --from=client-builder ${APP_HOME}/rats/static/webpack_bundles ${APP_HOME}/rats/static/webpack_bundles
COPY --from=client-builder ${APP_HOME}/webpack-stats.json ${APP_HOME}/webpack-stats.json

FROM python:3.14-slim-bookworm AS python-run-stage

ARG APP_HOME=/app

WORKDIR ${APP_HOME}

RUN addgroup --system --gid 1000 django \
  && adduser --system --uid 1000 --ingroup django --home /home/django django


RUN apt-get update && apt-get install --no-install-recommends -y \
  libpq5 \
  wait-for-it \
  && rm -rf /var/lib/apt/lists/*


COPY --chown=django:django --chmod=755 ./compose/production/django/entrypoint /entrypoint
COPY --chown=django:django --chmod=755 ./compose/production/django/start /start
COPY --chown=django:django --chmod=755 ./compose/production/django/celery/worker/start /start-celeryworker
COPY --chown=django:django --chmod=755 ./compose/production/django/celery/beat/start /start-celerybeat
COPY --chown=django:django --chmod=755 ./compose/production/django/celery/flower/start /start-flower

# venv in its own layer so a code-only change does not re-push it
COPY --from=python-build-stage --chown=django:django /opt/venv /opt/venv
COPY --from=python-build-stage --chown=django:django ${APP_HOME} ${APP_HOME}

RUN chown django:django ${APP_HOME}

ENV PATH="/opt/venv/bin:$PATH"

USER 1000

ENTRYPOINT ["/entrypoint"]
