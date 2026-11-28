# Template Django + Next.js + Nginx + PostgreSQL

Squelette de projet dockerisé :

| Service    | Rôle                                                        | Dossier                       |
|------------|-------------------------------------------------------------|-------------------------------|
| `nginx`    | Point d'entrée (`:8080`), redirige `/api` `/admin` → Django, le reste → Next.js | `srcs/requirements/nginx`     |
| `api`      | Django + Django REST Framework (runserver en dev, gunicorn en prod) | `srcs/requirements/api`       |
| `frontend` | Next.js (React, TypeScript, Tailwind)                       | `srcs/requirements/frontend`  |
| `db`       | PostgreSQL 17                                               | volume Docker                 |

## Démarrer un nouveau projet

1. Sur GitHub : **Use this template** → créer le repo, puis le cloner.
2. Initialiser :

   ```sh
   make init          # = ./scripts/init.sh all
   make dev           # http://localhost:8080
   ```

`make init` fait trois choses (lançables séparément) :

| Commande             | Action                                                                                  |
|----------------------|-----------------------------------------------------------------------------------------|
| `make init-env`      | Génère `srcs/.env` : mot de passe DB, `SECRET_KEY` Django, compte admin (nom + mot de passe aléatoires) |
| `make init-backend`  | Crée le venv `srcs/requirements/api/.venv` et le projet Django (`config`) dans `srcs/requirements/api/django` |
| `make init-frontend` | Crée le projet Next.js + Tailwind dans `srcs/requirements/frontend` (via `create-next-app@latest`) |

Rien n'est écrasé si ça existe déjà ; ajouter `--force` pour régénérer : `./scripts/init.sh env --force`.

Variables optionnelles : `PROJECT_NAME=monprojet`, `ADMIN_USERNAME=florian`, `ADMIN_EMAIL=...`, `PYTHON=python3.13`.

```sh
ADMIN_USERNAME=florian ./scripts/init.sh env
```

Les identifiants admin sont affichés à la fin de `init-env` et restent dans `srcs/.env`.
Le compte est créé au premier démarrage du conteneur `api` (aucune action s'il existe déjà).

> Sur un clone d'un projet déjà initialisé, `make init` ne recrée que ce qui manque (venv, `.env`).

## Commandes

```sh
make dev | make prod       # build + up (MODE=dev par défaut)
make detach                # en arrière-plan
make logs SERVICE=api
make exec SERVICE=api      # shell dans le conteneur
make manage CMD="startapp blog"
make down | clean | fclean # fclean supprime aussi les volumes (DB comprise)
```

## Travailler hors Docker avec le venv

La DB est publiée sur `127.0.0.1:5432` en dev :

```sh
source srcs/requirements/api/.venv/bin/activate
set -a; source srcs/.env; set +a
export POSTGRES_HOST=localhost SECRET_KEY=$DJANGO_SECRET_KEY DEBUG=true
cd srcs/requirements/api/django && python manage.py runserver
```

## Notes

- Les volumes sont préfixés par `COMPOSE_PROJECT_NAME` : chaque projet a sa propre base.
- Les dépendances Python sont dans `srcs/requirements/api/init.d/requirements.txt` (utilisées par le venv et l'image).
- Les templates copiés à l'init (`settings.py`, `urls.py`, `next.config.ts`) sont dans `scripts/templates/`.
- En dev, `makemigrations` tourne au démarrage : commitez les migrations générées. En prod, l'API refuse de démarrer s'il en manque.
