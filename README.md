# Template Django + Next.js + Nginx + PostgreSQL

Dockerized project skeleton:

| Service    | Role                                                        | Folder                        |
|------------|-------------------------------------------------------------|-------------------------------|
| `nginx`    | Entry point (`:8090`), routes `/api` `/admin` → Django, everything else → Next.js | `srcs/requirements/nginx`     |
| `api`      | Django + Django REST Framework (runserver in dev, gunicorn in prod) | `srcs/requirements/api`       |
| `frontend` | Next.js (React, TypeScript, Tailwind)                       | `srcs/requirements/frontend`  |
| `db`       | PostgreSQL 17                                               | Docker volume                 |

## Starting a new project

1. On GitHub: **Use this template** → create the repo, then clone it.
2. Initialize (once only):

   ```sh
   ./scripts/init.sh
   make dev           # http://localhost:8090
   ```

The default port is 8090. To run several projects at once, give each its own port in `srcs/.env`
(`NGINX_PORT` and `SERVER_NAME`): 8091, 8092, etc.

`./scripts/init.sh` does everything in one go:

- generates `srcs/.env`: DB password, Django `SECRET_KEY`, admin account (random username + password);
- creates the venv `srcs/requirements/api/.venv` and the Django project (`config`) in `srcs/requirements/api/django`;
- creates the Next.js + Tailwind project in `srcs/requirements/frontend` (via `create-next-app@latest`).

Once it completes successfully, it **deletes the `scripts/` folder** (itself and the templates): it is no longer needed.
Add `--keep` to keep it. On failure, everything it created is rolled back and it can be run again.
It refuses to run if the project is already initialized.

Optional variables: `PROJECT_NAME=myproject`, `ADMIN_USERNAME=florian`, `ADMIN_EMAIL=...`, `PYTHON=python3.13`.

```sh
ADMIN_USERNAME=florian ./scripts/init.sh
```

The admin credentials are printed at the end and kept in `srcs/.env`.
The account is created on the first start of the `api` container (no-op if it already exists).

> On a clone of an already initialized project: copy `srcs/.env.example` to `srcs/.env` and fill it in,
> then `python3 -m venv srcs/requirements/api/.venv && srcs/requirements/api/.venv/bin/pip install -r srcs/requirements/api/init.d/requirements.txt` if you need the venv.

## Commands

```sh
make dev | make prod       # build + up (MODE=dev by default)
make detach                # in the background
make logs SERVICE=api
make exec SERVICE=api      # shell in the container
make manage CMD="startapp blog"
make down | clean | fclean # fclean also removes the volumes (DB included)
```

## Working outside Docker with the venv

The DB is not published on the host. To use the venv, first add `ports: ["127.0.0.1:5432:5432"]` to the `db` service in `srcs/docker-compose.dev.yml`:

```sh
source srcs/requirements/api/.venv/bin/activate
set -a; source srcs/.env; set +a
export POSTGRES_HOST=localhost SECRET_KEY=$DJANGO_SECRET_KEY DEBUG=true
cd srcs/requirements/api/django && python manage.py runserver
```

## Notes

- Volumes are prefixed with `COMPOSE_PROJECT_NAME`: each project gets its own database.
- Python dependencies are in `srcs/requirements/api/init.d/requirements.txt` (used by both the venv and the image).
- The templates copied during init (`settings.py`, `urls.py`, `next.config.ts`) live in `scripts/templates/` (deleted along with the script).
- API views require a logged-in user by default: set `permission_classes = [AllowAny]` on the public ones.
- From the browser, call the API with relative URLs (`/api/...`); from Next.js server code, use `http://api:8000/api/...`.
- In dev, `makemigrations` runs on startup: commit the generated migrations. In prod, the API refuses to start if any are missing.
