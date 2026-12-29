# Project

Replace this line when starting a project: what the app does, and for whom.

Django REST API + Next.js behind nginx, with PostgreSQL. Everything runs in Docker.
Setup and the full command list are in `README.md`.

## Hard rules

- **Never add a comment to the code.** No `#`, `//`, `/* */`, JSX comments or docstrings.
  - This holds even where comments still exist: they are being removed, so never imitate them, and never add a new one.
  - Use clear names and small functions instead. Explain the reasoning in your reply, not in the file.
  - Before finishing, check your diff: no added line may contain a comment.
  - Only exceptions: functional directives (`eslint-disable`, `noqa`, shebang) when unavoidable, and the comments already in the `Makefile`,
    which can stay.
- **Commit format: `action(where): message`**, on a single line, nothing else.
  - No body, no footer, no `Co-Authored-By`, no mention of Claude or AI, in commits or pull requests.
  - `action`: `feat`, `fix`, `refactor`, `perf`, `style`, `test`, `remove`, `chore`
  - `where`: the feature or area touched (`auth`, `nginx`, `settings`...), always present
  - Example: `fix(auth): keep the session after a password change`
- **Commit or push only when asked.**
- **Never run `make fclean`, `make vre` or `make prune` without asking.** The first two delete the
  database, the last one affects every Docker project on the machine.
- Never print or commit `srcs/.env`.

## Layout

- `srcs/requirements/api/django/`: Django project (`config/`), one folder per app
- `srcs/requirements/api/init.d/`: `requirements.txt` and the container entrypoint
- `srcs/requirements/frontend/src/`: Next.js (App Router, TypeScript, Tailwind v4)
- `srcs/requirements/nginx/{dev,prod}/default.conf`: routing
- `srcs/docker-compose.{dev,prod}.yml`

If `api/django/` does not exist, the project is not initialized yet: see `README.md`. Until then, the
Django and Next.js config files live in `scripts/templates/`.

## Commands

Run from the root. `MODE` defaults to `dev`.

| Command | Use |
|---|---|
| `make detach` | Build and start in the background (`make dev` stays attached) |
| `docker compose -f srcs/docker-compose.dev.yml logs --tail=100 api` | Read logs (`make logs` never exits) |
| `make manage CMD="test"` | Django tests, stack running |
| `make manage CMD="makemigrations"` | Create migrations |
| `npm run lint` and `npx tsc --noEmit` | Frontend checks, from `srcs/requirements/frontend` |

Before saying a change is done: run the tests if Django changed, lint and type check if the frontend changed.

## How things fit together

- **Routing**: nginx sends `/api/` and `/admin/` to Django, everything else to Next.js. API routes start
  with `/api/` and end with a slash.
- **Calling the API**: relative URLs (`/api/...`) from the browser, `http://api:8000/api/...` from Next.js
  server code. Never a public host or port.
- **Permissions**: DRF views require a logged-in user by default. Public views set
  `permission_classes = [AllowAny]`.
- **Auth**: Django sessions, so authenticated writes need the CSRF token.
- **Dev and prod**: they have separate nginx and compose files. Apply every change to both.

## Recipes

- **New Django app**: `make manage CMD="startapp <name>"`, add it to `INSTALLED_APPS`, include its
  `urls.py` under `/api/` in `config/urls.py`.
- **Model change**: commit the migration with the model. Prod refuses to start if one is missing.
- **New environment variable**: add it to `srcs/.env.example` and to both compose files. `.env` is not
  passed to the containers automatically.
- **Python dependency**: pin it in `init.d/requirements.txt`, then `make detach`.
- **npm dependency**: install it, then `make down` and `make detach`. Without `down`, the container keeps
  its old `node_modules`.
- **Next.js**: read `srcs/requirements/frontend/AGENTS.md`, if present, before writing frontend code. Keep
  the Tailwind rule in `next.config.ts`.
