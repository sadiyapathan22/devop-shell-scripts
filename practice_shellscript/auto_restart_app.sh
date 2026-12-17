#!/bin/bash

APP_DIR="$HOME/devop-shell-scripts/day05/two-tier-flask-app"

DOCKER_COMPOSE="docker compose"

if docker ps | grep -q "flask-app"; then
	echo "Container is running"
else 
	cd "$APP_DIR" || exit 1	
	$DOCKER_COMPOSE up -d
	echo "backup started on $(date)"
fi
