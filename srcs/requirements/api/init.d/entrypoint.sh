#!/bin/bash
set -e

RED="\033[031m"
BOLD="\033[001m"
RESET="\033[000m"
log() { echo -e "${BOLD}${RED}- $*${RESET}"; }

if [[ ! -f manage.py ]]; then
    log "No Django project in /code: run 'make init-backend' first"
    exit 1
fi

if [[ $MAKEMIGRATIONS = true ]]; then
    log "Making migrations"
    python manage.py makemigrations
fi

if [[ $MIGRATION = true ]]; then
    log "Checking migrations are up to date"
    if ! python manage.py makemigrations --check --dry-run; then
        log "Models changed without migration: run makemigrations and commit the files"
        exit 1
    fi
    log "Migrating"
    python manage.py migrate --noinput
fi

# Creates the admin account from DJANGO_SUPERUSER_* once (no-op when it exists)
if [[ $CREATE_SUPERUSER = true && -n $DJANGO_SUPERUSER_USERNAME && -n $DJANGO_SUPERUSER_PASSWORD ]]; then
    if python manage.py shell -c "
import os, sys
from django.contrib.auth import get_user_model
sys.exit(0 if get_user_model().objects.filter(username=os.environ['DJANGO_SUPERUSER_USERNAME']).exists() else 1)
"; then
        log "Superuser '$DJANGO_SUPERUSER_USERNAME' already exists"
    else
        log "Creating superuser '$DJANGO_SUPERUSER_USERNAME'"
        python manage.py createsuperuser --noinput
    fi
fi

if [[ $COLLECTSTATIC = true ]]; then
    log "Collecting static files"
    python manage.py collectstatic --noinput
fi

exec "$@"
