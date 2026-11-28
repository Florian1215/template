##### Base build
FROM python:3.13-slim AS base

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

EXPOSE 8000

RUN apt-get update -y \
    && apt-get install -y --no-install-recommends postgresql-client \
    && rm -rf /var/lib/apt/lists/*

COPY init.d /init.d
RUN pip install -r /init.d/requirements.txt && chmod 755 /init.d/entrypoint.sh

# Run as the host user so files written to the bind mounts stay owned by that user
ARG UID=1000
ARG GID=1000
RUN groupadd -o -g ${GID} app \
    && useradd -o -m -u ${UID} -g ${GID} app \
    && mkdir -p /code /staticfiles \
    && chown app:app /code /staticfiles

WORKDIR /code
ENTRYPOINT ["/init.d/entrypoint.sh"]

##### Development build
FROM base AS development

USER app
CMD ["python", "manage.py", "runserver", "0.0.0.0:8000"]

##### Production build
FROM base AS production

COPY --chown=app:app django /code

USER app
CMD ["gunicorn", "--workers", "4", "--bind", "0.0.0.0:8000", "--access-logfile", "-", "config.wsgi:application"]
