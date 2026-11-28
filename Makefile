####################################################### VARIABLE #######################################################
SRCS_D		:=	srcs
MODE		?=	dev
COMPOSE_F	?=	$(SRCS_D)/docker-compose.$(MODE).yml
SERVICE		?=	#Leave blank for every service
TAIL		?=	100

# The containers run as the host user so bind-mounted files keep the right owner
export HOST_UID	:=	$(shell id -u)
export HOST_GID	:=	$(shell id -g)

######################################################## FLAGS #########################################################
COMPOSE		=	docker compose -f $(COMPOSE_F)
DSHELL		=	/bin/sh
INIT		=	./scripts/init.sh

######################################################## RULES #########################################################
.DEFAULT_GOAL = all

.PHONY: help
help		:
			@echo "Setup:   make init | init-env | init-backend | init-frontend"
			@echo "Run:     make [all|dev|prod|detach|down|logs|exec SERVICE=api|ps]"
			@echo "Clean:   make clean | fclean | re | vre | prune"
			@echo "Options: MODE=dev|prod SERVICE=<name> TAIL=<lines>"

################################################### INITIALISATION ####################################################
.PHONY: init init-env init-backend init-frontend
init		:
			$(INIT) all
init-env	:
			$(INIT) env
init-backend:
			$(INIT) backend
init-frontend:
			$(INIT) frontend

####################################################### DOCKER ########################################################
.PHONY: all
all			:	check-env
			$(COMPOSE) up --build $(SERVICE)

.PHONY: dev prod
dev			:
			$(MAKE) all MODE=dev
prod		:
			$(MAKE) all MODE=prod

.PHONY: check-env
check-env	:
			@test -f $(SRCS_D)/.env || { echo "Missing $(SRCS_D)/.env: run 'make init' (or 'make init-env')"; exit 1; }

CMDS		:=	up build down ps ls images top
.PHONY: $(CMDS)
$(CMDS)		:
			$(COMPOSE) $@ $(SERVICE)

.PHONY: detach
detach		:	check-env
			$(COMPOSE) up --build --detach $(SERVICE)

.PHONY: logs
logs		:
			$(COMPOSE) logs -f --tail=$(TAIL) $(SERVICE)

.PHONY: exec
exec		:
			$(COMPOSE) exec $(SERVICE) $(DSHELL)

.PHONY: manage
manage		:
			$(COMPOSE) exec api python manage.py $(CMD)

######################################################## CLEAN #########################################################
.PHONY: clean
clean		:
			$(COMPOSE) down --rmi local --remove-orphans

.PHONY: fclean
fclean		:	dusting
			$(COMPOSE) down -v --rmi all --remove-orphans

.PHONY: dusting
dusting		:
			find . -path ./.git -prune -o -type d -name __pycache__ -prune -exec rm -rf {} +

.PHONY: prune
prune		:
			docker system prune -af

.PHONY: re
re			:	clean all

.PHONY: vre
vre			:	fclean all
