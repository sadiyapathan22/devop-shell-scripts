.PHONY: build up down clean
DOCKER_COMPOSE := docker compose

OS := $(shell uname -s)

build:
ifeq ($(OS), Linux)
	@echo "Running in $(OS)"
	$(DOCKER_COMPOSE) build
endif
ifeq ($(OS), Windows_NT)
	@echo "Running in $(OS)"
	$(DOCKER_COMPOSE) build
endif
up:
	$(DOCKER_COMPOSE) up -d

down:
	$(DOCKER_COMPOSE) down

clean:
	docker system prune 
