# syntax=docker/dockerfile:1
# check=error=true
FROM --platform=$BUILDPLATFORM docker.io/node:26.14-bookworm-slim@sha256:c54438ba7af5c051f986abcbd084d07111a0c442343f3c27941806a4dddcb57c AS client-builder

ARG APP_HOME=/app
WORKDIR ${APP_HOME}
COPY ./package.json ./package-lock.json ${APP_HOME}/
RUN npm ci
COPY ./webpack ${APP_HOME}/webpack
COPY ./rats/static ${APP_HOME}/rats/static
RUN npm run build
FROM ghcr.io/astral-sh/uv:0.13.17@sha256:8378047194bd6f361220fb1a9af9cebb3f348ae967f2c7d5997d47fc3dd64fe9 AS uv

FROM python:3.14-slim-bookworm@sha256:b295aff0442bf828c71e01c8e6f4eab2076635fd84acc31099132efda6baffb7 AS python-build-stage

COPY --from=uv /uv /bin/uv

ENV UV_COMPILE_BYTECODE=1 UV_LINK_MODE=copy UV_PYTHON_DOWNLOADS=0 UV_PROJECT_ENVIRONMENT=/opt/venv

ARG APP_HOME=/app

WORKDIR ${APP_HOME}

RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt,sharing=locked \
    rm -f /etc/apt/apt.conf.d/docker-clean \
  && apt-get update && apt-get install --no-install-recommends -y \
  build-essential \
  libpq-dev

RUN --mount=type=cache,target=/root/.cache/uv \
    --mount=type=bind,source=uv.lock,target=uv.lock \
    --mount=type=bind,source=pyproject.toml,target=pyproject.toml \
    uv sync --locked --no-install-project --no-dev
COPY . ${APP_HOME}
# runtime user cannot write __pycache__ under the root-owned app dir
RUN python -m compileall -q -j0 --invalidation-mode unchecked-hash ${APP_HOME}
COPY --from=client-builder ${APP_HOME}/rats/static/webpack_bundles ${APP_HOME}/rats/static/webpack_bundles
COPY --from=client-builder ${APP_HOME}/webpack-stats.json ${APP_HOME}/webpack-stats.json
# placeholders only satisfy settings import, collectstatic touches no service
RUN DJANGO_SETTINGS_MODULE=config.settings.production \
    DJANGO_SECRET_KEY=collectstatic-build-only \
    DATABASE_URL=postgres://build:build@localhost/build \
    DJANGO_GCP_STORAGE_BUCKET_NAME=build \
    DJANGO_ADMIN_URL=build/ \
    MAILGUN_API_KEY=build \
    MAILGUN_DOMAIN=build \
    SENTRY_DSN= \
    /opt/venv/bin/python manage.py collectstatic --noinput

FROM python:3.14-slim-bookworm@sha256:b295aff0442bf828c71e01c8e6f4eab2076635fd84acc31099132efda6baffb7 AS python-run-stage

ARG APP_HOME=/app

WORKDIR ${APP_HOME}

RUN addgroup --system --gid 1000 django \
  && adduser --system --uid 1000 --ingroup django --home /home/django django


RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt,sharing=locked \
    rm -f /etc/apt/apt.conf.d/docker-clean \
  && apt-get update && apt-get install --no-install-recommends -y \
  libpq5 \
  wait-for-it


COPY --link --chmod=755 ./compose/production/django/entrypoint /entrypoint
COPY --link --chmod=755 ./compose/production/django/start /start
COPY --link --chmod=755 ./compose/production/django/celery/worker/start /start-celeryworker
COPY --link --chmod=755 ./compose/production/django/celery/beat/start /start-celerybeat
COPY --link --chmod=755 ./compose/production/django/celery/flower/start /start-flower

# venv in its own layer so a code-only change does not re-push it
COPY --link --from=python-build-stage /opt/venv /opt/venv
COPY --link --from=python-build-stage ${APP_HOME} ${APP_HOME}

ENV PATH="/opt/venv/bin:$PATH"
ENV DJANGO_SETTINGS_MODULE=config.settings.production \
    PYTHONUNBUFFERED=1 \
    PYTHONFAULTHANDLER=1

USER 1000

ENTRYPOINT ["/entrypoint"]
